const router = require('express').Router();
const { sql, getPool } = require('../db');
const { wrap, back, idList } = require('./helpers');

const STATUSES = ['Open', 'In Progress', 'Completed', 'Cancelled'];

// List projects with optional status filter and title search.
router.get('/', wrap(async (req, res) => {
  const status = STATUSES.includes(req.query.status) ? req.query.status : '';
  const q = (req.query.q || '').trim();
  const pool = await getPool();
  const projects = (await pool.request()
    .input('status', sql.VarChar(12), status || null)
    .input('q', sql.VarChar(160), q ? `%${q}%` : null)
    .query(`
      SELECT p.ProjectID, p.Title, p.Budget, p.Deadline, p.Status, p.ExperienceLevel, p.PostedDate,
             c.ClientName, s.ServiceName,
             (SELECT COUNT(*) FROM dbo.Proposal pr WHERE pr.ProjectID = p.ProjectID) AS Proposals,
             (SELECT STRING_AGG(sk.SkillName, ', ') FROM dbo.ProjectSkill ps
                JOIN dbo.Skill sk ON sk.SkillID = ps.SkillID WHERE ps.ProjectID = p.ProjectID) AS Skills
      FROM dbo.Project p
      JOIN dbo.Client c ON c.ClientID = p.ClientID
      LEFT JOIN dbo.AIService s ON s.ServiceID = p.ServiceID
      WHERE (@status IS NULL OR p.Status = @status)
        AND (@q IS NULL OR p.Title LIKE @q OR p.Description LIKE @q)
      ORDER BY p.PostedDate DESC, p.ProjectID DESC`)).recordset;
  res.render('projects/list', { title: 'Projects', projects, status, q, statuses: STATUSES });
}));

// Form to post a new project.
router.get('/new', wrap(async (req, res) => {
  const pool = await getPool();
  const [clients, services, skills] = await Promise.all([
    pool.request().query(`SELECT c.ClientID, c.ClientName FROM dbo.Client c
                           JOIN dbo.PlatformUser u ON u.UserID = c.ClientID
                           WHERE u.AccountStatus = 'Active' ORDER BY c.ClientName`),
    pool.request().query(`SELECT s.ServiceID, s.ServiceName, c.CategoryName FROM dbo.AIService s
                           JOIN dbo.AICategory c ON c.CategoryID = s.CategoryID
                           WHERE s.IsActive = 1 ORDER BY c.CategoryName, s.ServiceName`),
    pool.request().query(`SELECT s.SkillID, s.SkillName, c.CategoryName FROM dbo.Skill s
                           JOIN dbo.AICategory c ON c.CategoryID = s.CategoryID
                           ORDER BY c.CategoryName, s.SkillName`)
  ]);
  res.render('projects/new', {
    title: 'Post a project',
    clients: clients.recordset, services: services.recordset, skills: skills.recordset
  });
}));

// Create the project through sp_RegisterProject, then add numbered requirements.
router.post('/', wrap(async (req, res) => {
  const b = req.body;
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('ClientID', sql.Int, parseInt(b.ClientID, 10))
      .input('ServiceID', sql.Int, b.ServiceID ? parseInt(b.ServiceID, 10) : null)
      .input('Title', sql.VarChar(150), b.Title)
      .input('Description', sql.VarChar(2000), b.Description)
      .input('Budget', sql.Decimal(12, 2), b.Budget)
      .input('Deadline', sql.Date, b.Deadline)
      .input('ExperienceLevel', sql.VarChar(12), b.ExperienceLevel || 'Intermediate')
      .input('SkillIDs', sql.VarChar(200), idList(b.SkillIDs) || null)
      .output('NewProjectID', sql.Int)
      .execute('dbo.sp_RegisterProject');
    const id = result.output.NewProjectID;

    const lines = String(b.Requirements || '').split(/\r?\n/).map(s => s.trim()).filter(Boolean).slice(0, 20);
    for (let i = 0; i < lines.length; i++) {
      await pool.request()
        .input('ProjectID', sql.Int, id)
        .input('No', sql.TinyInt, i + 1)
        .input('Text', sql.VarChar(500), lines[i].slice(0, 500))
        .query(`INSERT INTO dbo.ProjectRequirement (ProjectID, RequirementNo, RequirementText)
                VALUES (@ProjectID, @No, @Text)`);
    }
    back(res, `/projects/${id}`, { msg: 'Project posted.' });
  } catch (err) {
    back(res, '/projects/new', { err });
  }
}));

// Project detail: everything about one project on one page.
router.get('/:id', wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  if (!Number.isInteger(id)) return res.status(404).render('error', { title: 'Not found', message: 'Invalid project.' });
  const pool = await getPool();
  const r = () => pool.request().input('id', sql.Int, id);

  const project = (await r().query(`
    SELECT p.*, c.ClientName, c.Industry, s.ServiceName, cat.CategoryName
    FROM dbo.Project p
    JOIN dbo.Client c ON c.ClientID = p.ClientID
    LEFT JOIN dbo.AIService s ON s.ServiceID = p.ServiceID
    LEFT JOIN dbo.AICategory cat ON cat.CategoryID = s.CategoryID
    WHERE p.ProjectID = @id`)).recordset[0];
  if (!project) return res.status(404).render('error', { title: 'Not found', message: 'Project not found.' });

  const [requirements, skills, proposals, assignment, freelancers] = await Promise.all([
    r().query(`SELECT RequirementNo, RequirementText, Priority FROM dbo.ProjectRequirement
               WHERE ProjectID = @id ORDER BY RequirementNo`),
    r().query(`SELECT s.SkillName, ps.RequiredLevel FROM dbo.ProjectSkill ps
               JOIN dbo.Skill s ON s.SkillID = ps.SkillID WHERE ps.ProjectID = @id`),
    r().query(`SELECT pr.*, f.FirstName + ' ' + f.LastName AS FreelancerName, f.AvgRating, f.HourlyRate
               FROM dbo.Proposal pr JOIN dbo.Freelancer f ON f.FreelancerID = pr.FreelancerID
               WHERE pr.ProjectID = @id ORDER BY pr.SubmittedDate, pr.ProposalID`),
    r().query(`SELECT a.*, pr.FreelancerID, f.FirstName + ' ' + f.LastName AS FreelancerName
               FROM dbo.Assignment a
               JOIN dbo.Proposal pr ON pr.ProposalID = a.ProposalID
               JOIN dbo.Freelancer f ON f.FreelancerID = pr.FreelancerID
               WHERE pr.ProjectID = @id`),
    r().query(`SELECT f.FreelancerID, f.FirstName + ' ' + f.LastName AS FreelancerName, f.HourlyRate
               FROM dbo.Freelancer f
               WHERE NOT EXISTS (SELECT 1 FROM dbo.Proposal pr WHERE pr.ProjectID = @id AND pr.FreelancerID = f.FreelancerID)
               ORDER BY f.FirstName`)
  ]);

  const asg = assignment.recordset[0] || null;
  let payments = [], reviews = [], disputes = [];
  if (asg) {
    const ra = () => pool.request().input('aid', sql.Int, asg.AssignmentID);
    [payments, reviews, disputes] = (await Promise.all([
      ra().query(`SELECT * FROM dbo.Payment WHERE AssignmentID = @aid ORDER BY PaymentDate, PaymentID`),
      ra().query(`SELECT r.*, COALESCE(fr.FirstName + ' ' + fr.LastName, cr.ClientName) AS ReviewerName,
                         COALESCE(fe.FirstName + ' ' + fe.LastName, ce.ClientName) AS RevieweeName
                  FROM dbo.Review r
                  LEFT JOIN dbo.Freelancer fr ON fr.FreelancerID = r.ReviewerUserID
                  LEFT JOIN dbo.Client     cr ON cr.ClientID     = r.ReviewerUserID
                  LEFT JOIN dbo.Freelancer fe ON fe.FreelancerID = r.RevieweeUserID
                  LEFT JOIN dbo.Client     ce ON ce.ClientID     = r.RevieweeUserID
                  WHERE r.AssignmentID = @aid ORDER BY r.ReviewDate`),
      ra().query(`SELECT d.*, a.FullName AS AdminName FROM dbo.Dispute d
                  LEFT JOIN dbo.Admin a ON a.AdminID = d.AdminID
                  WHERE d.AssignmentID = @aid ORDER BY d.RaisedDate`)
    ])).map(x => x.recordset);
  }

  res.render('projects/detail', {
    title: project.Title, project,
    requirements: requirements.recordset, skills: skills.recordset,
    proposals: proposals.recordset, asg, freelancers: freelancers.recordset,
    payments, reviews, disputes
  });
}));

module.exports = router;
