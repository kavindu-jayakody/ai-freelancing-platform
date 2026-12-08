const router = require('express').Router();
const { getPool } = require('../db');
const { wrap } = require('./helpers');

router.get('/', wrap(async (req, res) => {
  const pool = await getPool();
  const [summary, payments] = (await Promise.all([
    pool.request().query('SELECT * FROM dbo.vw_ProjectPaymentSummary ORDER BY ProjectID'),
    pool.request().query(`
      SELECT TOP 50 pay.*, p.ProjectID, p.Title
      FROM dbo.Payment pay
      JOIN dbo.Assignment a ON a.AssignmentID = pay.AssignmentID
      JOIN dbo.Proposal pr ON pr.ProposalID = a.ProposalID
      JOIN dbo.Project p ON p.ProjectID = pr.ProjectID
      ORDER BY pay.PaymentDate DESC, pay.PaymentID DESC`)
  ])).map(x => x.recordset);
  res.render('payments', { title: 'Payments', summary, payments });
}));

module.exports = router;
