const { query } = require('./src/db/database');
async function test() {
  try {
    console.log('测试查询...');
    const orders = await query('SELECT * FROM orders WHERE verify_code = ?', ['SYE37B']);
    console.log('查询结果:', orders.length);
    if (orders.length > 0) {
      console.log('订单:', orders[0]);
    }
    process.exit(0);
  } catch (e) {
    console.error('错误:', e.message);
    process.exit(1);
  }
}
test();
