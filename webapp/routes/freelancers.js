const router = require('express').Router();
const { sql, getPool } = require('../db');
const { wrap, back, idList } = require('./helpers');

// All freelancers (view) + skill search (stored procedure).
router.get('/', wrap(async (req, res) => {
  const pool = await getPool();
  const skillIds = idList(req.query.skills);
  const minRating = req.query.minRating ? Number(req.query.minRating) : 0;
  const matchAll = req.query.matchAll === '1';

  const skills = (await pool.request().query(`
    SELECT s.SkillID, s.SkillName, c.CategoryName FROM dbo.Skill s
    JOIN dbo.AICategory c ON c.CategoryID = s.CategoryID ORDER BY c.CategoryName, s.SkillName`)).recordset;

  let matches = null;
  if (skillIds) {
    matches = (await pool.request()
      .input('SkillIDs', sql.VarChar(200), skillIds)
      .input('MinRating', sql.Decimal(3, 2), minRating)
      .input('MatchAll', sql.Bit, matchAll ? 1 : 0)
      .execute('dbo.sp_FindFreelancersBySkills')).recordset;
  }

  const freelancers = (await pool.request().query(`
    SELECT * FROM dbo.vw_FreelancerProjectSummary ORDER BY FreelancerName`)).recordset;

  res.render('freelancers/list', {
    title: 'Freelancers', freelancers, skills, matches,
    selected: skillIds ? skillIds.split(',').map(Number) : [], minRating, matchAll
  });
}));

// Form to add a freelancer.
router.get('/new', wrap(async (req, res) => {
  const pool = await getPool();
  const skills = (await pool.request().query(`
    SELECT s.SkillID, s.SkillName FROM dbo.Skill s ORDER BY s.SkillName`)).recordset;
  res.render('freelancers/new', { title: 'Add Freelancer', skills });
}));

// Create PlatformUser + Freelancer (+ skills) in one transaction.
router.post('/', wrap(async (req, res) => {
  const b = req.body;
  const pool = await getPool();
  const tx = new sql.Transaction(pool);
  try {
    await tx.begin();
    const user = await new sql.Request(tx)
      .input('email', sql.VarChar(120), b.Email)
      .input('pw', sql.NVarChar(100), b.Password)
      .input('phone', sql.VarChar(20), b.Phone || null)
      .input('city', sql.VarChar(60), b.City || null)
      .input('country', sql.VarChar(60), b.Country)
      .query(`INSERT INTO dbo.PlatformUser (Email, PasswordHash, Phone, City, Country, UserType)
              OUTPUT inserted.UserID
              VALUES (@email, HASHBYTES('SHA2_256', @pw), @phone, @city, @country, 'Freelancer')`);
    const id = user.recordset[0].UserID;
    await new sql.Request(tx)
      .input('id', sql.Int, id)
      .input('fn', sql.VarChar(50), b.FirstName)
      .input('ln', sql.VarChar(50), b.LastName)
      .input('head', sql.VarChar(120), b.Headline)
      .input('bio', sql.VarChar(1000), b.Bio || null)
      .input('rate', sql.Decimal(8, 2), b.HourlyRate)
      .input('exp', sql.TinyInt, parseInt(b.ExperienceYears || '0', 10))
      .query(`INSERT INTO dbo.Freelancer (FreelancerID, FirstName, LastName, Headline, Bio, HourlyRate, ExperienceYears)
              VALUES (@id, @fn, @ln, @head, @bio, @rate, @exp)`);
    const ids = idList(b.SkillIDs);
    if (ids) {
      await new sql.Request(tx)
        .input('id', sql.Int, id)
        .input('list', sql.VarChar(200), ids)
        .input('lvl', sql.VarChar(12), b.ProficiencyLevel || 'Intermediate')
        .query(`INSERT INTO dbo.FreelancerSkill (FreelancerID, SkillID, ProficiencyLevel)
                SELECT @id, CAST(value AS INT), @lvl FROM STRING_SPLIT(@list, ',')`);
    }
    await tx.commit();
    back(res, `/freelancers/${id}`, { msg: 'Freelancer added.' });
  } catch (err) {
    try { await tx.rollback(); } catch (_) {}
    back(res, '/freelancers/new', { err });
  }
}));

// Activate / suspend a freelancer account.
router.post('/:id/account', wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const st = ['Active', 'Suspended', 'Deactivated'].includes(req.body.AccountStatus) ? req.body.AccountStatus : 'Active';
  try {
    const pool = await getPool();
    await pool.request().input('id', sql.Int, id).input('st', sql.VarChar(12), st)
      .query(`UPDATE dbo.PlatformUser SET AccountStatus = @st WHERE UserID = @id AND UserType = 'Freelancer'`);
    back(res, `/freelancers/${id}`, { msg: `Account set to ${st}.` });
  } catch (err) { back(res, `/freelancers/${id}`, { err }); }
}));

// One freelancer's profile.
router.get('/:id', wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const pool = await getPool();
  const r = () => pool.request().input('id', sql.Int, id);
  const f = (await r().query(`
    SELECT f.*, u.Email, u.City, u.Country, u.AccountStatus, v.TotalProposals, v.AcceptedProposals,
           v.ActiveAssignments, v.CompletedAssignments, v.TotalContractValue, v.NetEarnings
    FROM dbo.Freelancer f
    JOIN dbo.PlatformUser u ON u.UserID = f.FreelancerID
    JOIN dbo.vw_FreelancerProjectSummary v ON v.FreelancerID = f.FreelancerID
    WHERE f.FreelancerID = @id`)).recordset[0];
  if (!f) return res.status(404).render('error', { title: 'Not found', message: 'Freelancer not found.' });

  const [skills, services, work, reviews] = (await Promise.all([
    r().query(`SELECT s.SkillName, c.CategoryName, fs.ProficiencyLevel, fs.YearsOfExperience
               FROM dbo.FreelancerSkill fs JOIN dbo.Skill s ON s.SkillID = fs.SkillID
               JOIN dbo.AICategory c ON c.CategoryID = s.CategoryID WHERE fs.FreelancerID = @id`),
    r().query(`SELECT s.ServiceName, fs.PricingModel, fs.Rate, fs.DeliveryDays
               FROM dbo.FreelancerService fs JOIN dbo.AIService s ON s.ServiceID = fs.ServiceID
               WHERE fs.FreelancerID = @id`),
    r().query(`SELECT p.ProjectID, p.Title, pr.BidAmount, pr.Status AS ProposalStatus, p.Status AS ProjectStatus
               FROM dbo.Proposal pr JOIN dbo.Project p ON p.ProjectID = pr.ProjectID
               WHERE pr.FreelancerID = @id ORDER BY pr.SubmittedDate DESC`),
    r().query(`SELECT r.Rating, r.Comment, r.ReviewDate, c.ClientName
               FROM dbo.Review r JOIN dbo.Client c ON c.ClientID = r.ReviewerUserID
               WHERE r.RevieweeUserID = @id ORDER BY r.ReviewDate DESC`)
  ])).map(x => x.recordset);

  res.render('freelancers/detail', { title: `${f.FirstName} ${f.LastName}`, f, skills, services, work, reviews });
}));

module.exports = router;
