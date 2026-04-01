const { query } = require('./src/db/database');
async function genCodes() {
  const orders = await query('SELECT id, order_no FROM orders WHERE status = ? AND (verify_code IS NULL OR verify_code = ?)', ['paid', '']);
  console.log('待生成核销码订单:', orders.length);
  
  for (const o of orders) {
    const code = 'ORD' + o.id + Date.now().toString().slice(-6);
    await query('UPDATE orders SET verify_code = ? WHERE id = ?', [code, o.id]);
    console.log('订单', o.order_no, '-> 核销码', code);
  }
  
  const updated = await query('SELECT id, order_no, verify_code FROM orders WHERE status = ?', ['paid']);
  updated.forEach(o => console.log('订单:', o.order_no, '核销码:', o.verify_code));
  
  process.exit(0);
}
genCodes();
