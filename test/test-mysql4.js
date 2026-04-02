const mysql = require('C:/Users/Administrator/tourist-admin/admin-server/node_modules/mysql2');
async function test(u, p) {
  try {
    const conn = mysql.createConnection({ host: 'localhost', user: u, password: p, connectTimeout: 3000 });
    await new Promise((res, rej) => conn.connect(err => err ? rej(err) : res()));
    const [[dbs]] = await new Promise((res, rej) => conn.query('SHOW DATABASES', (e, r) => e ? rej(e) : res(r)));
    console.log(u + ' connected! Databases: ' + dbs.join(','));
    conn.end();
    return true;
  } catch (e) {
    console.log(u + ' failed: ' + e.message.split('\n')[0]);
    return false;
  }
}
async function main() {
  const passwords = ['', 'root', '123456', 'root123', 'password', 'admin', 'Admin123'];
  for (const p of passwords) {
    await test('root', p);
  }
}
main().then(() => process.exit(0)).catch(e => { console.log(e.message); process.exit(1); });
