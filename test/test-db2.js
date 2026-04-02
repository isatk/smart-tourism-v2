const mysql = require('C:/Users/Administrator/tourist-admin/admin-server/node_modules/mysql2');
async function test() {
  const passwords = ['', 'root', 'root123'];
  for (const pwd of passwords) {
    try {
      const conn = mysql.createConnection({
        host: 'localhost', user: 'root', password: pwd, database: 'weiqing'
      });
      await new Promise((resolve, reject) => {
        conn.connect((err) => { if (err) reject(err); else resolve(); });
      });
      console.log('Connected to weiqing with password:', JSON.stringify(pwd));
      const rows = await new Promise((resolve, reject) => {
        conn.query("SHOW Tables", (err, r) => { if (err) reject(err); else resolve(r); });
      });
      console.log('Tables count:', rows.length);
      const adminTables = rows.filter(r => Object.values(r)[0].toLowerCase().includes('admin'));
      console.log('Admin tables:', adminTables.map(r => Object.values(r)[0]));
      conn.end();
      break;
    } catch (e) {
      console.log('Failed with password', JSON.stringify(pwd), ':', e.message.split('\n')[0]);
    }
  }
}
test();
