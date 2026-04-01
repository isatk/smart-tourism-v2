const { query } = require('./src/db/database');

async function createFavorites() {
  try {
    // 创建收藏表 (不设置DEFAULT CURRENT_TIMESTAMP)
    const sql1 = `CREATE TABLE IF NOT EXISTS favorites (
      id BIGINT PRIMARY KEY AUTO_INCREMENT,
      user_id BIGINT NOT NULL,
      type VARCHAR(20) NOT NULL,
      item_id BIGINT NOT NULL,
      create_time DATETIME NULL,
      UNIQUE KEY uk_user_item (user_id, type, item_id),
      INDEX idx_user (user_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4`;
    
    await query(sql1);
    console.log('favorites表创建成功!');
  } catch(e) {
    console.error('favorites表创建失败:', e.message);
  }
  process.exit(0);
}

createFavorites();
