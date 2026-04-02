const mysql = require('C:/Users/Administrator/tourist-admin/admin-server/node_modules/mysql2');
async function testAll(u, pwds, db) {
  for (const pwd of pwds) {
    try {
      const conn = mysql.createConnection({ host: 'localhost', user: u, password: pwd, database: db, connectTimeout: 2000 });
      await new Promise((res, rej) => conn.connect(err => err ? rej(err) : res()));
      const [[dbs]] = await new Promise((res, rej) => conn.query('SHOW DATABASES', (e, r) => e ? rej(e) : res(r)));
      console.log('SUCCESS ' + u + '/' + pwd + ': ' + dbs.join(','));
      conn.end();
      return true;
    } catch (e) {}
  }
  return false;
}
async function main() {
  const pwds = ['', 'root', '123456', 'tourist', 'tourist123', 'tourist123456', 'YourStrongPassword123', 'your_strong_password_here_min_32_chars', 'password', 'admin', 'Admin123'];
  const users = ['root', 'tourist', 'weiqing_user'];
  
  for (const u of users) {
    const found = await testAll(u, pwds, '');
    if (found) break;
  }
}
main().then(() => process.exit(0)).catch(e => { console.log(e.message); process.exit(1); });
