const router = require('express').Router();
const { sql, getPool } = require('../db');
const { wrap, back } = require('./helpers');

const STATUSES = ['Open', 'Under Review', 'Resolved', 'Closed'];

// Admin home: disputes + links to the other admin tasks.
router.get('/', wrap(async (req, res) => {
  const pool = await getPool();
  const [disputes, admins] = (await Promise.all([
    pool.request().query(`
      SELECT d.*, p.ProjectID, p.Title, a.FullName AS AdminName,
             COALESCE(f.FirstName + ' ' + f.LastName, c.ClientName) AS RaisedByName
      FROM dbo.Dispute d
      JOIN dbo.Assignment asg ON asg.AssignmentID = d.AssignmentID
      JOIN dbo.Proposal pr ON pr.ProposalID = asg.ProposalID
      JOIN dbo.Project p ON p.ProjectID = pr.ProjectID
      LEFT JOIN dbo.Admin a ON a.AdminID = d.AdminID
      LEFT JOIN dbo.Freelancer f ON f.FreelancerID = d.RaisedByUserID
      LEFT JOIN dbo.Client c ON c.ClientID = d.RaisedByUserID
      ORDER BY CASE d.Status WHEN 'Open' THEN 0 WHEN 'Under Review' THEN 1 ELSE 2 END, d.RaisedDate DESC`),
    pool.request().query(`SELECT AdminID, FullName FROM dbo.Admin WHERE IsActive = 1 ORDER BY FullName`)
  ])).map(x => x.recordset);
  res.render('admin/index', { title: 'Admin', disputes, admins });
}));

// Resolve a dispute.
router.post('/disputes/:id', wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const status = STATUSES.includes(req.body.Status) ? req.body.Status : 'Resolved';
  try {
    const pool = await getPool();
    await pool.request()
      .input('id', sql.Int, id)
      .input('st', sql.VarChar(12), status)
      .input('admin', sql.Int, req.body.AdminID ? parseInt(req.body.AdminID, 10) : null)
      .input('res', sql.VarChar(1000), req.body.Resolution || null)
      .query(`UPDATE dbo.Dispute
              SET Status = @st, AdminID = @admin, Resolution = @res,
                  ResolvedDate = CASE WHEN @st IN ('Resolved','Closed')
                                      THEN ISNULL(ResolvedDate, CAST(GETDATE() AS DATE)) ELSE NULL END
              WHERE DisputeID = @id`);
    back(res, '/admin', { msg: `Dispute #${id} updated.` });
  } catch (err) { back(res, '/admin', { err }); }
}));

// AI categories, skills and services.
router.get('/catalogue', wrap(async (req, res) => {
  const pool = await getPool();
  const [categories, skills, services] = (await Promise.all([
    pool.request().query(`
      SELECT c.CategoryID, c.CategoryName, c.Description,
             (SELECT COUNT(*) FROM dbo.Skill s WHERE s.CategoryID = c.CategoryID) AS Skills,
             (SELECT COUNT(*) FROM dbo.AIService s WHERE s.CategoryID = c.CategoryID) AS Services
      FROM dbo.AICategory c ORDER BY c.CategoryName`),
    pool.request().query(`
      SELECT s.SkillID, s.SkillName, c.CategoryName,
             (SELECT COUNT(*) FROM dbo.FreelancerSkill fs WHERE fs.SkillID = s.SkillID) AS Freelancers
      FROM dbo.Skill s JOIN dbo.AICategory c ON c.CategoryID = s.CategoryID
      ORDER BY c.CategoryName, s.SkillName`),
    pool.request().query(`
      SELECT s.ServiceID, s.ServiceName, s.IsActive, c.CategoryName,
             (SELECT COUNT(*) FROM dbo.FreelancerService fs WHERE fs.ServiceID = s.ServiceID) AS Freelancers
      FROM dbo.AIService s JOIN dbo.AICategory c ON c.CategoryID = s.CategoryID
      ORDER BY c.CategoryName, s.ServiceName`)
  ])).map(x => x.recordset);
  res.render('admin/catalogue', { title: 'Skills and Services', categories, skills, services });
}));

router.post('/skills', wrap(async (req, res) => {
  try {
    const pool = await getPool();
    await pool.request()
      .input('name', sql.VarChar(80), req.body.SkillName)
      .input('cat', sql.Int, parseInt(req.body.CategoryID, 10))
      .input('desc', sql.VarChar(300), req.body.Description || null)
      .query('INSERT INTO dbo.Skill (SkillName, CategoryID, Description) VALUES (@name, @cat, @desc)');
    back(res, '/admin/catalogue', { msg: 'Skill added.' });
  } catch (err) { back(res, '/admin/catalogue', { err }); }
}));

router.post('/services', wrap(async (req, res) => {
  try {
    const pool = await getPool();
    await pool.request()
      .input('name', sql.VarChar(100), req.body.ServiceName)
      .input('cat', sql.Int, parseInt(req.body.CategoryID, 10))
      .input('desc', sql.VarChar(400), req.body.Description || null)
      .query('INSERT INTO dbo.AIService (ServiceName, CategoryID, Description) VALUES (@name, @cat, @desc)');
    back(res, '/admin/catalogue', { msg: 'Service added.' });
  } catch (err) { back(res, '/admin/catalogue', { err }); }
}));

router.post('/services/:id/toggle', wrap(async (req, res) => {
  try {
    const pool = await getPool();
    await pool.request().input('id', sql.Int, parseInt(req.params.id, 10))
      .query('UPDATE dbo.AIService SET IsActive = 1 - IsActive WHERE ServiceID = @id');
    back(res, '/admin/catalogue', { msg: 'Service updated.' });
  } catch (err) { back(res, '/admin/catalogue', { err }); }
}));

module.exports = router;
