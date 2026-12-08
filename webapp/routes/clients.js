const router = require('express').Router();
const { sql, getPool } = require('../db');
const { wrap, back } = require('./helpers');

router.get('/', wrap(async (req, res) => {
  const pool = await getPool();
  const clients = (await pool.request().query(
    'SELECT * FROM dbo.vw_ClientProjectSummary ORDER BY ClientName')).recordset;
  res.render('clients/list', { title: 'Clients', clients });
}));

// Form to add a client.
router.get('/new', (req, res) => res.render('clients/new', { title: 'Add Client' }));

// Create PlatformUser + Client in one transaction.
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
              VALUES (@email, HASHBYTES('SHA2_256', @pw), @phone, @city, @country, 'Client')`);
    const id = user.recordset[0].UserID;
    await new sql.Request(tx)
      .input('id', sql.Int, id)
      .input('name', sql.VarChar(100), b.ClientName)
      .input('type', sql.VarChar(12), b.ClientType)
      .input('ind', sql.VarChar(60), b.Industry)
      .input('web', sql.VarChar(200), b.Website || null)
      .input('reg', sql.VarChar(30), b.CompanyRegNo || null)
      .query(`INSERT INTO dbo.Client (ClientID, ClientName, ClientType, Industry, Website, CompanyRegNo)
              VALUES (@id, @name, @type, @ind, @web, @reg)`);
    await tx.commit();
    back(res, `/clients/${id}`, { msg: 'Client added.' });
  } catch (err) {
    try { await tx.rollback(); } catch (_) {}
    back(res, '/clients/new', { err });
  }
}));

// Activate / suspend a client account.
router.post('/:id/account', wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const st = ['Active', 'Suspended', 'Deactivated'].includes(req.body.AccountStatus) ? req.body.AccountStatus : 'Active';
  try {
    const pool = await getPool();
    await pool.request().input('id', sql.Int, id).input('st', sql.VarChar(12), st)
      .query(`UPDATE dbo.PlatformUser SET AccountStatus = @st WHERE UserID = @id AND UserType = 'Client'`);
    back(res, `/clients/${id}`, { msg: `Account set to ${st}.` });
  } catch (err) { back(res, `/clients/${id}`, { err }); }
}));

router.get('/:id', wrap(async (req, res) => {
  const id = parseInt(req.params.id, 10);
  const pool = await getPool();
  const c = (await pool.request().input('id', sql.Int, id).query(`
    SELECT v.*, c.Website, c.CompanyRegNo, u.Email, u.City, u.Country, u.AccountStatus
    FROM dbo.vw_ClientProjectSummary v
    JOIN dbo.Client c ON c.ClientID = v.ClientID
    JOIN dbo.PlatformUser u ON u.UserID = v.ClientID
    WHERE v.ClientID = @id`)).recordset[0];
  if (!c) return res.status(404).render('error', { title: 'Not found', message: 'Client not found.' });
  const projects = (await pool.request().input('id', sql.Int, id).query(`
    SELECT ProjectID, Title, Budget, Deadline, Status FROM dbo.Project
    WHERE ClientID = @id ORDER BY PostedDate DESC`)).recordset;
  res.render('clients/detail', { title: c.ClientName, c, projects });
}));

module.exports = router;
