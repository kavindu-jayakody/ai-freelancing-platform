// Small helpers shared by the route files.
const { friendlyError } = require('../db');

// Wraps an async route so errors go to the Express error handler.
const wrap = fn => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

// Redirect back with a success or error notice in the query string.
function back(res, url, { msg, err } = {}) {
  const sep = url.includes('?') ? '&' : '?';
  if (err) return res.redirect(`${url}${sep}err=${encodeURIComponent(friendlyError(err))}`);
  return res.redirect(`${url}${sep}msg=${encodeURIComponent(msg || 'Saved.')}`);
}

// Turns a checkbox value (string or array) into "1,4,8".
function idList(value) {
  if (!value) return '';
  return (Array.isArray(value) ? value : [value]).map(v => parseInt(v, 10)).filter(Number.isInteger).join(',');
}

module.exports = { wrap, back, idList };
