const { query } = require('./src/db/database');

async function fixImages() {
  try {
    console.log('开始修复订单图片...\n');

    // 景点图片映射
    const attractionImages = {
      1: 'https://picsum.photos/400/300?random=1',
      6: 'https://picsum.photos/400/300?random=6',
      7: 'https://picsum.photos/400/300?random=7',
      8: 'https://picsum.photos/400/300?random=8',
      9: 'https://picsum.photos/400/300?random=9',
      10: 'https://picsum.photos/400/300?random=10'
    };

    // 酒店图片映射
    const hotelImages = {
      1: 'https://picsum.photos/400/300?random=20',
      5: 'https://picsum.photos/400/300?random=25',
      6: 'https://picsum.photos/400/300?random=26',
      7: 'https://picsum.photos/400/300?random=27'
    };

    // 餐厅图片映射
    const restaurantImages = {
      1: 'https://picsum.photos/400/300?random=30',
      5: 'https://picsum.photos/400/300?random=35',
      6: 'https://picsum.photos/400/300?random=36',
      7: 'https://picsum.photos/400/300?random=37'
    };

    // 更新景点订单图片
    for (const [itemId, imageUrl] of Object.entries(attractionImages)) {
      await query(
        'UPDATE orders SET item_image = ? WHERE type = ? AND item_id = ?',
        [imageUrl, 'ticket', itemId]
      );
    }
    console.log('景点订单图片已更新');

    // 更新酒店订单图片
    for (const [itemId, imageUrl] of Object.entries(hotelImages)) {
      await query(
        'UPDATE orders SET item_image = ? WHERE type = ? AND item_id = ?',
        [imageUrl, 'hotel', itemId]
      );
    }
    console.log('酒店订单图片已更新');

    // 更新餐厅订单图片
    for (const [itemId, imageUrl] of Object.entries(restaurantImages)) {
      await query(
        'UPDATE orders SET item_image = ? WHERE type = ? AND item_id = ?',
        [imageUrl, 'restaurant', itemId]
      );
    }
    console.log('餐厅订单图片已更新');

    console.log('\n图片修复完成!');

    // 验证
    console.log('\n用户7的订单详情:');
    const orders = await query(
      'SELECT id, type, item_name, item_image, status FROM orders WHERE user_id = 7'
    );
    orders.forEach(o => {
      console.log('  [' + o.type + '] ' + o.item_name);
      console.log('    图片: ' + (o.item_image || '无'));
      console.log('    状态: ' + o.status);
    });

    process.exit(0);
  } catch (e) {
    console.error('修复失败:', e.message);
    process.exit(1);
  }
}

fixImages();
