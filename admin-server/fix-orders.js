const { query } = require('./src/db/database');

async function fixOrders() {
  try {
    console.log('开始修复订单数据...\n');

    // 修复景点订单
    const ticketOrders = await query(`
      UPDATE orders o 
      LEFT JOIN attractions a ON o.item_id = a.id AND o.type = 'ticket'
      SET o.item_name = a.name
      WHERE o.type = 'ticket' AND a.name IS NOT NULL
    `);
    console.log('修复景点订单:', ticketOrders.affectedRows, '条');

    // 修复酒店订单
    const hotelOrders = await query(`
      UPDATE orders o 
      LEFT JOIN hotels h ON o.item_id = h.id AND o.type = 'hotel'
      SET o.item_name = h.name
      WHERE o.type = 'hotel' AND h.name IS NOT NULL
    `);
    console.log('修复酒店订单:', hotelOrders.affectedRows, '条');

    // 修复餐厅订单
    const restOrders = await query(`
      UPDATE orders o 
      LEFT JOIN restaurants r ON o.item_id = r.id AND o.type = 'restaurant'
      SET o.item_name = r.name
      WHERE o.type = 'restaurant' AND r.name IS NOT NULL
    `);
    console.log('修复餐厅订单:', restOrders.affectedRows, '条');

    console.log('\n修复完成!');
    
    // 验证修复结果
    console.log('\n验证用户7的订单:');
    const orders = await query('SELECT id, type, item_name, status FROM orders WHERE user_id = 7');
    orders.forEach(o => {
      console.log('  [' + o.type + '] ' + o.item_name + ' (' + o.status + ')');
    });

    process.exit(0);
  } catch (e) {
    console.error('修复失败:', e.message);
    process.exit(1);
  }
}

fixOrders();
