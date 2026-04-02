const mysql = require('C:/Users/Administrator/tourist-admin/admin-server/node_modules/mysql2');
async function main() {
  try {
    // Try with socket connection
    const conn = mysql.createConnection({ socketPath: 'D:/JspStudy/MySQL/mysql.sock', user: 'root', password: '', database: 'tourist_db', connectTimeout: 5000 });
    await new Promise((res, rej) => conn.connect(err => err ? rej(err) : res()));
    const [rows] = await new Promise((res, rej) => conn.query('SELECT DATABASE() as db', (e, r) => e ? rej(e) : res(r)));
    console.log('Connected to: ' + rows[0].db);
    const [tables] = await new Promise((res, rej) => conn.query('SHOW Tables', (e, r) => e ? rej(e) : res(r)));
    console.log('tourist_db tables: ' + tables.length);
    conn.end();
  } catch (e) {
    console.log('Socket failed: ' + e.message.split('\n')[0]);
  }
  
  try {
    // Try TCP with empty password
    const conn2 = mysql.createConnection({ host: 'localhost', user: 'root', password: '', database: 'tourist_db', connectTimeout: 5000 });
    await new Promise((res, rej) => conn2.connect(err => err ? rej(err) : res()));
    const [rows2] = await new Promise((res, rej) => conn2.query('SELECT DATABASE() as db', (e, r) => e ? rej(e) : res(r)));
    console.log('TCP Connected to: ' + rows2[0].db);
    conn2.end();
  } catch (e) {
    console.log('TCP failed: ' + e.message.split('\n')[0]);
  }
  
  try {
    // Try TCP with empty password, no database
    const conn3 = mysql.createConnection({ host: 'localhost', user: 'root', password: '', connectTimeout: 5000 });
    await new Promise((res, rej) => conn3.connect(err => err ? rej(err) : res()));
    const [[dbs]] = await new Promise((res, rej) => conn3.query('SHOW DATABASES', (e, r) => e ? rej(e) : res(r)));
    console.log('TCP all DBs: ' + dbs.join(','));
    conn3.end();
  } catch (e) {
    console.log('TCP all DBs failed: ' + e.message.split('\n')[0]);
  }
}
main().then(() => process.exit(0)).catch(e => { console.log(e.message); process.exit(1); });
