const router = require('express').Router();
const { getPool } = require('../db');
const { wrap } = require('./helpers');

router.get('/', wrap(async (req, res) => {
  const pool = await getPool();
  const stats = (await pool.request().query(`
    SELECT
      (SELECT COUNT(*) FROM dbo.Project)                              AS Projects,
      (SELECT COUNT(*) FROM dbo.Project WHERE Status = 'Open')        AS OpenProjects,
      (SELECT COUNT(*) FROM dbo.Project WHERE Status = 'In Progress') AS InProgress,
      (SELECT COUNT(*) FROM dbo.Project WHERE Status = 'Completed')   AS Completed,
      (SELECT COUNT(*) FROM dbo.Freelancer)                           AS Freelancers,
      (SELECT COUNT(*) FROM dbo.Client)                               AS Clients,
      (SELECT COUNT(*) FROM dbo.Proposal WHERE Status IN ('Pending','Shortlisted')) AS PendingProposals,
      (SELECT ISNULL(SUM(Amount), 0) FROM dbo.Payment WHERE Status = 'Completed')      AS PaymentVolume,
      (SELECT ISNULL(SUM(PlatformFee), 0) FROM dbo.Payment WHERE Status = 'Completed') AS PlatformRevenue,
      (SELECT COUNT(*) FROM dbo.Dispute WHERE Status IN ('Open','Under Review'))       AS OpenDisputes
  `)).recordset[0];

  const recent = (await pool.request().query(`
    SELECT TOP 6 p.ProjectID, p.Title, p.Budget, p.Status, p.PostedDate, c.ClientName
    FROM dbo.Project p JOIN dbo.Client c ON c.ClientID = p.ClientID
    ORDER BY p.PostedDate DESC, p.ProjectID DESC
  `)).recordset;

  const topFreelancers = (await pool.request().query(`
    SELECT TOP 5 FreelancerID, FreelancerName, Headline, AvgRating, NetEarnings
    FROM dbo.vw_FreelancerProjectSummary
    ORDER BY NetEarnings DESC
  `)).recordset;

  res.render('dashboard', { title: 'Dashboard', stats, recent, topFreelancers });
}));

module.exports = router;
