const mysql = require('mysql2');
const connection = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'root123',
  database: 'weiqing',
  port: 3306
});
connection.connect((err) => {
  if (err) {
    console.log('Connect error:', err.message);
    return;
  }
  console.log('Connected to MySQL');
  connection.query("SHOW Tables LIKE 'admin%'", (err, results) => {
    if (err) {
      console.log('Query error:', err.message);
      return;
    }
    console.log('Admin tables:', JSON.stringify(results));
    connection.end();
  });
});
