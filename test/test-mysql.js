const mysql = require('C:/Users/Administrator/tourist-admin/admin-server/node_modules/mysql2');
async function test(u, p, db) {
  try {
    const conn = mysql.createConnection({ host: 'localhost', user: u, password: p, database: db, connectTimeout: 3000 });
    await new Promise((res, rej) => conn.connect(err => err ? rej(err) : res()));
    const [r] = await new Promise((res, rej) => conn.query('SELECT 1 as n', (e, r2) => e ? rej(e) : res(r2)));
    const [tables] = await new Promise((res, rej) => conn.query('SHOW Tables LIKE "admin%"', (e, r2) => e ? rej(e) : res(r2)));
    const names = tables.map(t => Object.values(t)[0]).join(',');
    console.log(u + '/' + db + ' connected! tables: ' + names);
    conn.end();
    return true;
  } catch (e) {
    console.log(u + '/' + db + ' failed: ' + e.message.split('\n')[0]);
    return false;
  }
}
async function main() {
  // Try tourist user with various passwords
  await test('tourist', 'your_strong_password_here_min_32_chars', 'weiqing');
  await test('tourist', 'your_strong_password_here_min_32_chars', 'tourist_db');
  // Try tourist without password
  await test('tourist', '', 'weiqing');
  await test('tourist', '', 'tourist_db');
}
main().then(() => process.exit(0)).catch(e => { console.log(e.message); process.exit(1); });
