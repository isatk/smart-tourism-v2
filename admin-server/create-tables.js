const { query } = require('./src/db/database');

async function createTables() {
  try {
    // 创建收藏表
    await query(`
      CREATE TABLE IF NOT EXISTS favorites (
        id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id BIGINT NOT NULL COMMENT '用户ID',
        type VARCHAR(20) NOT NULL COMMENT '类型: attraction/hotel/restaurant',
        item_id BIGINT NOT NULL COMMENT '项目ID',
        create_time DATETIME NULL,
        INDEX idx_user_id (user_id),
        INDEX idx_type (type),
        INDEX idx_user_type (user_id, type)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收藏表'
    `);
    console.log('favorites表创建成功!');

    // 创建用户优惠券表
    await query(`
      CREATE TABLE IF NOT EXISTS user_coupons (
        id BIGINT PRIMARY KEY AUTO_INCREMENT,
        user_id BIGINT NOT NULL COMMENT '用户ID',
        coupon_id BIGINT NOT NULL COMMENT '优惠券ID',
        status VARCHAR(20) DEFAULT 'unused' COMMENT '状态: unused/used/expired',
        create_time DATETIME NULL,
        use_time DATETIME NULL COMMENT '使用时间',
        INDEX idx_user_id (user_id),
        INDEX idx_status (status)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户优惠券表'
    `);
    console.log('user_coupons表创建成功!');

    console.log('所有表创建完成!');
    process.exit(0);
  } catch (e) {
    console.error('失败:', e.message);
    process.exit(1);
  }
}

createTables();
