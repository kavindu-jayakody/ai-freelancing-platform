// Shared SQL Server connection pool for the whole app.
require('dotenv').config();

const useWindowsAuth = (process.env.DB_AUTH || 'sql').toLowerCase() === 'windows';
const sql = useWindowsAuth ? require('mssql/msnodesqlv8') : require('mssql');

const server = process.env.DB_SERVER || 'localhost';
const instance = process.env.DB_INSTANCE || '';
const port = process.env.DB_PORT ? parseInt(process.env.DB_PORT, 10) : undefined;
const database = process.env.DB_DATABASE || 'AIFreelanceDB';

let config;
if (useWindowsAuth) {
  const driver = process.env.DB_ODBC_DRIVER || 'ODBC Driver 17 for SQL Server';
  const host = instance ? `${server}\\${instance}` : (port ? `${server},${port}` : server);
  config = {
    connectionString: `Driver={${driver}};Server=${host};Database=${database};Trusted_Connection=yes;TrustServerCertificate=yes;`
  };
} else {
  config = {
    server,
    database,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    port,
    options: {
      instanceName: port ? undefined : (instance || undefined),
      encrypt: false,
      trustServerCertificate: true
    },
    pool: { max: 10, min: 0, idleTimeoutMillis: 30000 }
  };
}

let poolPromise = null;

function getPool() {
  if (!poolPromise) {
    poolPromise = new sql.ConnectionPool(config)
      .connect()
      .then(pool => {
        console.log(`Connected to ${database}`);
        return pool;
      })
      .catch(err => {
        poolPromise = null; // allow a retry on the next request
        throw err;
      });
  }
  return poolPromise;
}

// Turns SQL Server errors (including trigger THROW messages) into readable text.
function friendlyError(err) {
  if (!err) return 'Unknown error';
  const msg = err.originalError?.info?.message || err.message || String(err);
  if (/Login failed/i.test(msg)) return 'Database login failed - check DB_USER / DB_PASSWORD in .env.';
  if (/Failed to connect|ECONNREFUSED|ESOCKET|ETIMEOUT/i.test(msg)) return 'Cannot reach SQL Server - check DB_SERVER / DB_INSTANCE / DB_PORT in .env and that TCP/IP is enabled.';
  if (/CHECK constraint/i.test(msg)) return 'Value not allowed by a CHECK constraint: ' + msg;
  if (/UNIQUE KEY|duplicate key/i.test(msg)) return 'Duplicate value: ' + msg;
  if (/FOREIGN KEY/i.test(msg)) return 'Related record missing or still in use: ' + msg;
  return msg;
}

module.exports = { sql, getPool, friendlyError };
