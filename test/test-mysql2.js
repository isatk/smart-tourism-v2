const mysql = require('C:/Users/Administrator/tourist-admin/admin-server/node_modules/mysql2');
async function test(u, p, db) {
  try {
    const conn = mysql.createConnection({ host: 'localhost', user: u, password: p, database: db, connectTimeout: 3000 });
    await new Promise((res, rej) => conn.connect(err => err ? rej(err) : res()));
    const [tables] = await new Promise((res, rej) => conn.query('SHOW Tables', (e, r) => e ? rej(e) : res(r)));
    const names = tables.map(t => Object.values(t)[0]).join(',');
    console.log(u + '/' + db + ' connected! Tables count: ' + tables.length + ', First 5: ' + names.split(',').slice(0, 5).join(','));
    conn.end();
    return true;
  } catch (e) {
    console.log(u + '/' + db + ' failed: ' + e.message.split('\n')[0]);
    return false;
  }
}
async function main() {
  // Try JSPStudy/MySQL common passwords
  const common = ['', 'root', '123456', 'root123', 'password'];
  for (const db of ['tourist_db', 'weiqing']) {
    for (const pwd of common) {
      await test('root', pwd, db);
    }
  }
}
main().then(() => process.exit(0)).catch(e => { console.log(e.message); process.exit(1); });
