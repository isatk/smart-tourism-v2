const mysql = require('mysql2/promise');

async function fixImages() {
  const connection = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'root',
    database: 'tourist_db'
  });
  
  console.log('🔄 修复图片路径...');
  
  // 更新景点图片 (使用 /uploads/images/attractions/ 路径)
  await connection.execute("UPDATE attractions SET images = '[\"/uploads/images/attractions/gugong.jpg\"]' WHERE id = 1");
  await connection.execute("UPDATE attractions SET images = '[\"/uploads/images/attractions/greatwall.jpg\"]' WHERE id = 2");
  await connection.execute("UPDATE attractions SET images = '[\"/uploads/images/attractions/summerpalace.jpg\"]' WHERE id = 3");
  await connection.execute("UPDATE attractions SET images = '[\"/uploads/images/attractions/tiantan.jpg\"]' WHERE id = 4");
  
  // 更新酒店图片 (使用 /uploads/images/hotels/ 路径)
  await connection.execute("UPDATE hotels SET images = '[\"/uploads/images/hotels/hotel1.jpg\"]' WHERE id = 1");
  await connection.execute("UPDATE hotels SET images = '[\"/uploads/images/hotels/hotel2.jpg\"]' WHERE id = 2");
  await connection.execute("UPDATE hotels SET images = '[\"/uploads/images/hotels/hotel4.jpg\"]' WHERE id = 3");
  
  // 更新餐厅图片 (使用 /uploads/images/restaurants/ 路径)
  await connection.execute("UPDATE restaurants SET images = '[\"/uploads/images/restaurants/food1.jpg\"]' WHERE id = 1");
  await connection.execute("UPDATE restaurants SET images = '[\"/uploads/images/restaurants/food2.jpg\"]' WHERE id = 2");
  await connection.execute("UPDATE restaurants SET images = '[\"/uploads/images/restaurants/food3.jpg\"]' WHERE id = 3");
  
  // 更新轮播图 (使用 /uploads/images/banners/ 路径)
  await connection.execute("UPDATE banners SET image = '/uploads/images/banners/banner1.jpg' WHERE id = 1");
  await connection.execute("UPDATE banners SET image = '/uploads/images/banners/banner2.jpg' WHERE id = 2");
  await connection.execute("UPDATE banners SET image = '/uploads/images/banners/banner3.jpg' WHERE id = 3");
  
  console.log('✅ 图片路径已修复!');
  
  // 验证修复结果
  console.log('\n验证景点图片:');
  const [attractions] = await connection.execute("SELECT id, name, images FROM attractions");
  attractions.forEach(r => console.log(`  景点 ${r.id} (${r.name}): ${r.images}`));
  
  console.log('\n验证酒店图片:');
  const [hotels] = await connection.execute("SELECT id, name, images FROM hotels");
  hotels.forEach(r => console.log(`  酒店 ${r.id} (${r.name}): ${r.images}`));
  
  console.log('\n验证餐厅图片:');
  const [restaurants] = await connection.execute("SELECT id, name, images FROM restaurants");
  restaurants.forEach(r => console.log(`  餐厅 ${r.id} (${r.name}): ${r.images}`));
  
  console.log('\n验证轮播图:');
  const [banners] = await connection.execute("SELECT id, title, image FROM banners");
  banners.forEach(r => console.log(`  Banner ${r.id} (${r.title}): ${r.image}`));
  
  await connection.end();
}

fixImages().then(() => process.exit(0)).catch(err => {
  console.error('修复失败:', err);
  process.exit(1);
});
