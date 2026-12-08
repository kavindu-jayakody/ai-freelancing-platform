// Proposal -> Assignment -> Payment -> Review/Dispute actions.
// Each action redirects back to the project page with a message.
// Business rules (accepting, paying, reviewing) are enforced by the
// stored procedures and triggers in the database; their error messages
// are shown to the user.
const router = require('express').Router();
const { sql, getPool } = require('../db');
const { wrap, back } = require('./helpers');

async function projectOfAssignment(pool, assignmentId) {
  return (await pool.request().input('aid', sql.Int, assignmentId).query(`
    SELECT pr.ProjectID, pr.FreelancerID, p.ClientID
    FROM dbo.Assignment a
    JOIN dbo.Proposal pr ON pr.ProposalID = a.ProposalID
    JOIN dbo.Project  p  ON p.ProjectID   = pr.ProjectID
    WHERE a.AssignmentID = @aid`)).recordset[0];
}

// Freelancer sends a proposal (only while the project is Open).
router.post('/projects/:id/proposals', wrap(async (req, res) => {
  const projectId = parseInt(req.params.id, 10);
  const url = `/projects/${projectId}`;
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('ProjectID', sql.Int, projectId)
      .input('FreelancerID', sql.Int, parseInt(req.body.FreelancerID, 10))
      .input('CoverLetter', sql.VarChar(2000), req.body.CoverLetter)
      .input('BidAmount', sql.Decimal(12, 2), req.body.BidAmount)
      .input('EstimatedDays', sql.SmallInt, parseInt(req.body.EstimatedDays, 10))
      .query(`INSERT INTO dbo.Proposal (ProjectID, FreelancerID, CoverLetter, BidAmount, EstimatedDays)
              SELECT @ProjectID, @FreelancerID, @CoverLetter, @BidAmount, @EstimatedDays
              WHERE EXISTS (SELECT 1 FROM dbo.Project WHERE ProjectID = @ProjectID AND Status = 'Open')`);
    if (result.rowsAffected[0] === 0) return back(res, url, { err: new Error('Proposals can only be sent to Open projects.') });
    back(res, url, { msg: 'Proposal sent.' });
  } catch (err) { back(res, url, { err }); }
}));

// Client accepts a proposal -> sp_AcceptProposal -> Trigger 1 updates statuses.
router.post('/proposals/:id/accept', wrap(async (req, res) => {
  const proposalId = parseInt(req.params.id, 10);
  const pool = await getPool();
  const row = (await pool.request().input('id', sql.Int, proposalId)
    .query('SELECT ProjectID FROM dbo.Proposal WHERE ProposalID = @id')).recordset[0];
  const url = row ? `/projects/${row.ProjectID}` : '/projects';
  try {
    await pool.request()
      .input('ProposalID', sql.Int, proposalId)
      .input('StartDate', sql.Date, req.body.StartDate || null)
      .output('NewAssignmentID', sql.Int)
      .execute('dbo.sp_AcceptProposal');
    back(res, url, { msg: 'Proposal accepted. The project is now In Progress and other proposals were rejected by the trigger.' });
  } catch (err) { back(res, url, { err }); }
}));

// Shortlist / withdraw / reject a proposal that is still open.
router.post('/proposals/:id/status', wrap(async (req, res) => {
  const proposalId = parseInt(req.params.id, 10);
  const status = ['Shortlisted', 'Withdrawn', 'Rejected'].includes(req.body.Status) ? req.body.Status : null;
  const pool = await getPool();
  const row = (await pool.request().input('id', sql.Int, proposalId)
    .query('SELECT ProjectID FROM dbo.Proposal WHERE ProposalID = @id')).recordset[0];
  const url = row ? `/projects/${row.ProjectID}` : '/projects';
  if (!status) return back(res, url, { err: new Error('Invalid status.') });
  try {
    await pool.request().input('id', sql.Int, proposalId).input('st', sql.VarChar(12), status)
      .query(`UPDATE dbo.Proposal SET Status = @st
              WHERE ProposalID = @id AND Status IN ('Pending','Shortlisted')`);
    back(res, url, { msg: `Proposal marked ${status}.` });
  } catch (err) { back(res, url, { err }); }
}));

// Record a payment -> sp_RecordPayment (fee from UDF) -> Trigger 2 updates the balance.
router.post('/assignments/:id/payments', wrap(async (req, res) => {
  const aid = parseInt(req.params.id, 10);
  const pool = await getPool();
  const info = await projectOfAssignment(pool, aid);
  const url = info ? `/projects/${info.ProjectID}` : '/payments';
  try {
    await pool.request()
      .input('AssignmentID', sql.Int, aid)
      .input('Amount', sql.Decimal(12, 2), req.body.Amount)
      .input('PaymentType', sql.VarChar(10), req.body.PaymentType)
      .input('PaymentMethod', sql.VarChar(15), req.body.PaymentMethod)
      .input('Status', sql.VarChar(10), req.body.Status || 'Completed')
      .output('NewPaymentID', sql.Int)
      .execute('dbo.sp_RecordPayment');
    back(res, url, { msg: 'Payment recorded. Amount paid and outstanding balance were updated by the trigger.' });
  } catch (err) { back(res, url, { err }); }
}));

// Update progress percentage.
router.post('/assignments/:id/progress', wrap(async (req, res) => {
  const aid = parseInt(req.params.id, 10);
  const pool = await getPool();
  const info = await projectOfAssignment(pool, aid);
  const url = info ? `/projects/${info.ProjectID}` : '/projects';
  try {
    await pool.request().input('aid', sql.Int, aid).input('p', sql.TinyInt, parseInt(req.body.ProgressPercent, 10))
      .query(`UPDATE dbo.Assignment SET ProgressPercent = @p WHERE AssignmentID = @aid AND Status = 'Active'`);
    back(res, url, { msg: 'Progress updated.' });
  } catch (err) { back(res, url, { err }); }
}));

// Complete or terminate an assignment -> Trigger 4 closes the project.
router.post('/assignments/:id/status', wrap(async (req, res) => {
  const aid = parseInt(req.params.id, 10);
  const status = ['Completed', 'Terminated'].includes(req.body.Status) ? req.body.Status : null;
  const pool = await getPool();
  const info = await projectOfAssignment(pool, aid);
  const url = info ? `/projects/${info.ProjectID}` : '/projects';
  if (!status) return back(res, url, { err: new Error('Invalid status.') });
  try {
    await pool.request().input('aid', sql.Int, aid).input('st', sql.VarChar(12), status)
      .query(`UPDATE dbo.Assignment SET Status = @st WHERE AssignmentID = @aid AND Status = 'Active'`);
    back(res, url, { msg: status === 'Completed'
      ? 'Assignment completed. The trigger set the project to Completed.'
      : 'Assignment terminated. The trigger set the project to Cancelled.' });
  } catch (err) { back(res, url, { err }); }
}));

// Review: the client reviews the freelancer or the other way round. Trigger 3 validates it.
router.post('/assignments/:id/reviews', wrap(async (req, res) => {
  const aid = parseInt(req.params.id, 10);
  const pool = await getPool();
  const info = await projectOfAssignment(pool, aid);
  const url = info ? `/projects/${info.ProjectID}` : '/projects';
  if (!info) return back(res, url, { err: new Error('Assignment not found.') });
  const byClient = req.body.Reviewer !== 'freelancer';
  try {
    await pool.request()
      .input('aid', sql.Int, aid)
      .input('reviewer', sql.Int, byClient ? info.ClientID : info.FreelancerID)
      .input('reviewee', sql.Int, byClient ? info.FreelancerID : info.ClientID)
      .input('rating', sql.TinyInt, parseInt(req.body.Rating, 10))
      .input('comment', sql.VarChar(1000), req.body.Comment || null)
      .query(`INSERT INTO dbo.Review (AssignmentID, ReviewerUserID, RevieweeUserID, Rating, Comment)
              VALUES (@aid, @reviewer, @reviewee, @rating, @comment)`);
    back(res, url, { msg: 'Review saved. The average rating was updated by the trigger.' });
  } catch (err) { back(res, url, { err }); }
}));

// Raise a dispute on an assignment.
router.post('/assignments/:id/disputes', wrap(async (req, res) => {
  const aid = parseInt(req.params.id, 10);
  const pool = await getPool();
  const info = await projectOfAssignment(pool, aid);
  const url = info ? `/projects/${info.ProjectID}` : '/disputes';
  if (!info) return back(res, url, { err: new Error('Assignment not found.') });
  try {
    await pool.request()
      .input('aid', sql.Int, aid)
      .input('by', sql.Int, req.body.RaisedBy === 'freelancer' ? info.FreelancerID : info.ClientID)
      .input('type', sql.VarChar(15), req.body.DisputeType)
      .input('desc', sql.VarChar(1000), req.body.Description)
      .query(`INSERT INTO dbo.Dispute (AssignmentID, RaisedByUserID, DisputeType, Description)
              VALUES (@aid, @by, @type, @desc)`);
    back(res, url, { msg: 'Dispute raised. An admin will review it.' });
  } catch (err) { back(res, url, { err }); }
}));

module.exports = router;
