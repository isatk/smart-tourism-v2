const mysql = require('C:/Users/Administrator/tourist-admin/admin-server/node_modules/mysql2');
async function testDb(u, p, db) {
  try {
    const conn = mysql.createConnection({ host: 'localhost', user: u, password: p, database: db, connectTimeout: 5000 });
    await new Promise((res, rej) => conn.connect(err => err ? rej(err) : res()));
    const [rows] = await new Promise((res, rej) => conn.query('SHOW Tables', (e, r) => e ? rej(e) : res(r)));
    console.log('SUCCESS: ' + u + ' / ' + db + ' - Tables: ' + rows.length);
    conn.end();
    return true;
  } catch (e) {
    console.log('FAILED: ' + u + ' / ' + db + ' - ' + e.message.split('\n')[0]);
    return false;
  }
}
async function main() {
  const dbs = ['weiqing', 'tourist_db', 'mysql', 'information_schema'];
  const pwds = ['', 'root', '123456', 'tourist', 'tourist123', 'admin', 'Admin123', 'Tourist123', 'password', 'your_strong_password_here_min_32_chars'];
  for (const db of dbs) {
    for (const pwd of pwds) {
      await testDb('root', pwd, db);
    }
    for (const pwd of pwds) {
      await testDb('tourist', pwd, db);
    }
  }
}
main().then(() => process.exit(0)).catch(e => { console.log(e.message); process.exit(1); });
