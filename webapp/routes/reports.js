const router = require('express').Router();
const { sql, getPool, friendlyError } = require('../db');
const { wrap } = require('./helpers');

// Revenue report (sp_GetRevenueReport returns two result sets) + AI service report (view).
router.get('/', wrap(async (req, res) => {
  const year = new Date().getFullYear();
  const start = req.query.start || `${year}-01-01`;
  const end = req.query.end || `${year}-12-31`;
  const pool = await getPool();

  let monthly = [], byCategory = [], reportError = '';
  try {
    const result = await pool.request()
      .input('StartDate', sql.Date, start)
      .input('EndDate', sql.Date, end)
      .execute('dbo.sp_GetRevenueReport');
    monthly = result.recordsets[0] || [];
    byCategory = result.recordsets[1] || [];
  } catch (err) {
    reportError = friendlyError(err);
  }

  const services = (await pool.request().query(
    'SELECT * FROM dbo.vw_AIServiceReport ORDER BY CategoryName, ServiceName')).recordset;

  const totals = monthly.reduce((t, m) => ({
    gross: t.gross + Number(m.GrossVolume), fees: t.fees + Number(m.PlatformRevenue),
    paid: t.paid + Number(m.PaidToFreelancers), count: t.count + m.Payments
  }), { gross: 0, fees: 0, paid: 0, count: 0 });

  res.render('reports', { title: 'Reports', start, end, monthly, byCategory, services, totals, reportError });
}));

module.exports = router;
