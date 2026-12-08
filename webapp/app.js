require('dotenv').config();
const path = require('path');
const express = require('express');
const { getPool, friendlyError } = require('./db');

const app = express();

app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, 'public')));

// Values every page can use: current path for the menu, and ?msg= / ?err= notices.
app.use((req, res, next) => {
  res.locals.path = req.path;
  res.locals.msg = req.query.msg || '';
  res.locals.err = req.query.err || '';
  res.locals.money = v => (v === null || v === undefined) ? '-' :
    '$' + Number(v).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  res.locals.date = d => d ? new Date(d).toISOString().slice(0, 10) : '-';
  res.locals.badge = s => 'status status-' + String(s || '').toLowerCase().replace(/\s+/g, '-');
  next();
});

app.use('/', require('./routes/dashboard'));
app.use('/projects', require('./routes/projects'));
app.use('/', require('./routes/workflow'));
app.use('/freelancers', require('./routes/freelancers'));
app.use('/clients', require('./routes/clients'));
app.use('/payments', require('./routes/payments'));
app.use('/reports', require('./routes/reports'));
app.use('/admin', require('./routes/admin'));
app.get('/disputes', (req, res) => res.redirect('/admin'));

app.use((req, res) => res.status(404).render('error', { title: 'Not found', message: 'This page does not exist.' }));

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).render('error', { title: 'Something went wrong', message: friendlyError(err) });
});

const port = process.env.PORT || 3000;
if (require.main === module) {
  app.listen(port, () => {
    console.log(`AI Freelancing Platform running at http://localhost:${port}`);
    getPool().catch(err => console.error('Database connection failed:', friendlyError(err)));
  });
}

module.exports = app;
