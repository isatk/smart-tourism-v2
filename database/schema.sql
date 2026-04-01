-- =====================================================
-- 智慧旅游系统数据库设计
-- 数据库类型: MySQL 8.0+
-- 创建时间: 2026-03-24
-- =====================================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS tourist_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE tourist_db;

-- =====================================================
-- 1. 用户表
-- =====================================================
CREATE TABLE `users` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
  `openid` VARCHAR(64) UNIQUE COMMENT '微信OpenID',
  `unionid` VARCHAR(64) COMMENT '微信UnionID',
  `phone` VARCHAR(20) UNIQUE COMMENT '手机号',
  `nickname` VARCHAR(100) COMMENT '昵称',
  `avatar` VARCHAR(500) COMMENT '头像URL',
  `gender` TINYINT DEFAULT 0 COMMENT '性别: 0未知 1男 2女',
  `city` VARCHAR(50) COMMENT '城市',
  `balance` DECIMAL(10,2) DEFAULT 0 COMMENT '账户余额',
  `points` INT DEFAULT 0 COMMENT '积分',
  `status` TINYINT DEFAULT 1 COMMENT '状态: 0禁用 1正常',
  `last_login_time` DATETIME COMMENT '最后登录时间',
  `last_login_ip` VARCHAR(50) COMMENT '最后登录IP',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_phone` (`phone`),
  INDEX `idx_openid` (`openid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- =====================================================
-- 2. 管理员表
-- =====================================================
CREATE TABLE `admins` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `username` VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名',
  `password` VARCHAR(255) NOT NULL COMMENT '密码(加密)',
  `realname` VARCHAR(50) COMMENT '真实姓名',
  `phone` VARCHAR(20) COMMENT '手机号',
  `email` VARCHAR(100) COMMENT '邮箱',
  `avatar` VARCHAR(500) COMMENT '头像',
  `role_id` BIGINT COMMENT '角色ID',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `last_login_time` DATETIME,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';

-- =====================================================
-- 3. 角色表
-- =====================================================
CREATE TABLE `roles` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL COMMENT '角色名称',
  `code` VARCHAR(50) UNIQUE NOT NULL COMMENT '角色代码',
  `description` VARCHAR(200) COMMENT '描述',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

-- =====================================================
-- 4. 菜单表
-- =====================================================
CREATE TABLE `menus` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `parent_id` BIGINT DEFAULT 0 COMMENT '父菜单ID',
  `name` VARCHAR(50) NOT NULL COMMENT '菜单名称',
  `code` VARCHAR(50) COMMENT '菜单代码',
  `icon` VARCHAR(100) COMMENT '图标',
  `path` VARCHAR(200) COMMENT '路由路径',
  `type` TINYINT DEFAULT 1 COMMENT '类型: 1菜单 2按钮',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_parent` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜单表';

-- =====================================================
-- 5. 景点表
-- =====================================================
CREATE TABLE `attractions` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '景点名称',
  `subtitle` VARCHAR(200) COMMENT '副标题',
  `description` TEXT COMMENT '详细介绍',
  `location` VARCHAR(300) COMMENT '地址',
  `latitude` DECIMAL(10,8) COMMENT '纬度',
  `longitude` DECIMAL(11,8) COMMENT '经度',
  `rating` DECIMAL(2,1) DEFAULT 5.0 COMMENT '评分',
  `reviews` INT DEFAULT 0 COMMENT '评价数',
  `price` DECIMAL(10,2) DEFAULT 0 COMMENT '门票价格',
  `open_time` VARCHAR(100) COMMENT '开放时间',
  `close_time` VARCHAR(100) COMMENT '关闭时间',
  `max_people` INT COMMENT '最大承载量',
  `images` JSON COMMENT '图片列表',
  `videos` JSON COMMENT '视频列表',
  `tags` JSON COMMENT '标签',
  `facilities` JSON COMMENT '设施服务',
  `notice` TEXT COMMENT '游览须知',
  `highlights` TEXT COMMENT '亮点特色',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1 COMMENT '状态: 0下架 1上架',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_name` (`name`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='景点表';

-- =====================================================
-- 6. 景点门票表
-- =====================================================
CREATE TABLE `attraction_tickets` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `attraction_id` BIGINT NOT NULL COMMENT '景点ID',
  `name` VARCHAR(100) NOT NULL COMMENT '票种名称',
  `price` DECIMAL(10,2) NOT NULL COMMENT '价格',
  `original_price` DECIMAL(10,2) COMMENT '原价',
  `stock` INT DEFAULT 0 COMMENT '库存',
  `valid_days` INT DEFAULT 1 COMMENT '有效天数',
  `description` VARCHAR(500) COMMENT '描述',
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_attraction` (`attraction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='景点门票表';

-- =====================================================
-- 7. 酒店表
-- =====================================================
CREATE TABLE `hotels` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '酒店名称',
  `subtitle` VARCHAR(200) COMMENT '副标题',
  `description` TEXT COMMENT '详细介绍',
  `location` VARCHAR(300) COMMENT '地址',
  `latitude` DECIMAL(10,8) COMMENT '纬度',
  `longitude` DECIMAL(11,8) COMMENT '经度',
  `star` TINYINT COMMENT '星级',
  `rating` DECIMAL(2,1) DEFAULT 5.0 COMMENT '评分',
  `reviews` INT DEFAULT 0 COMMENT '评价数',
  `price` DECIMAL(10,2) DEFAULT 0 COMMENT '最低价',
  `images` JSON COMMENT '图片列表',
  `tags` JSON COMMENT '标签',
  `facilities` JSON COMMENT '设施',
  `services` JSON COMMENT '服务',
  `policies` TEXT COMMENT '政策',
  `sort` INT DEFAULT 0,
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_name` (`name`),
  INDEX `idx_star` (`star`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='酒店表';

-- =====================================================
-- 8. 酒店房间表
-- =====================================================
CREATE TABLE `hotel_rooms` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `hotel_id` BIGINT NOT NULL,
  `name` VARCHAR(100) NOT NULL COMMENT '房型名称',
  `size` VARCHAR(50) COMMENT '房间大小',
  `bed_type` VARCHAR(50) COMMENT '床型',
  `price` DECIMAL(10,2) NOT NULL COMMENT '价格',
  `original_price` DECIMAL(10,2) COMMENT '原价',
  `stock` INT DEFAULT 0 COMMENT '库存',
  `breakfast` VARCHAR(50) COMMENT '早餐',
  `facilities` JSON COMMENT '设施',
  `images` JSON COMMENT '图片',
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_hotel` (`hotel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='酒店房间表';

-- =====================================================
-- 9. 餐厅表
-- =====================================================
CREATE TABLE `restaurants` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '餐厅名称',
  `cuisine` VARCHAR(50) COMMENT '菜系',
  `location` VARCHAR(300) COMMENT '地址',
  `latitude` DECIMAL(10,8) COMMENT '纬度',
  `longitude` DECIMAL(11,8) COMMENT '经度',
  `rating` DECIMAL(2,1) DEFAULT 5.0 COMMENT '评分',
  `reviews` INT DEFAULT 0 COMMENT '评价数',
  `price` DECIMAL(10,2) DEFAULT 0 COMMENT '人均价格',
  `open_time` VARCHAR(100) COMMENT '营业时间',
  `images` JSON COMMENT '图片列表',
  `tags` JSON COMMENT '标签',
  `features` JSON COMMENT '特色服务',
  `description` TEXT COMMENT '介绍',
  `sort` INT DEFAULT 0,
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_name` (`name`),
  INDEX `idx_cuisine` (`cuisine`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='餐厅表';

-- =====================================================
-- 10. 餐厅套餐表
-- =====================================================
CREATE TABLE `restaurant_packages` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `restaurant_id` BIGINT NOT NULL,
  `name` VARCHAR(100) NOT NULL COMMENT '套餐名称',
  `description` VARCHAR(500) COMMENT '套餐描述',
  `price` DECIMAL(10,2) NOT NULL COMMENT '价格',
  `original_price` DECIMAL(10,2) COMMENT '原价',
  `serving` VARCHAR(50) COMMENT '适合人数',
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_restaurant` (`restaurant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='餐厅套餐表';

-- =====================================================
-- 11. 订单表
-- =====================================================
CREATE TABLE `orders` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `order_no` VARCHAR(32) UNIQUE NOT NULL COMMENT '订单号',
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `type` VARCHAR(20) NOT NULL COMMENT '订单类型: attraction/hotel/restaurant',
  `item_id` BIGINT NOT NULL COMMENT '商品ID',
  `item_name` VARCHAR(200) NOT NULL COMMENT '商品名称',
  `item_image` VARCHAR(500) COMMENT '商品图片',
  `quantity` INT DEFAULT 1 COMMENT '数量',
  `unit_price` DECIMAL(10,2) NOT NULL COMMENT '单价',
  `total_price` DECIMAL(10,2) NOT NULL COMMENT '总价',
  `discount_price` DECIMAL(10,2) DEFAULT 0 COMMENT '优惠金额',
  `actual_price` DECIMAL(10,2) NOT NULL COMMENT '实付金额',
  `visit_date` DATE COMMENT '游玩/入住日期',
  `leave_date` DATE COMMENT '离店日期',
  `contact_name` VARCHAR(50) COMMENT '联系人',
  `contact_phone` VARCHAR(20) COMMENT '联系电话',
  `remark` VARCHAR(500) COMMENT '备注',
  `coupon_id` BIGINT COMMENT '使用的优惠券ID',
  `coupon_amount` DECIMAL(10,2) DEFAULT 0 COMMENT '优惠券金额',
  `status` VARCHAR(20) DEFAULT 'pending' COMMENT '状态: pending/paid/used/cancelled/refund',
  `pay_time` DATETIME COMMENT '支付时间',
  `use_time` DATETIME COMMENT '使用时间',
  `cancel_time` DATETIME COMMENT '取消时间',
  `cancel_reason` VARCHAR(200) COMMENT '取消原因',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_user` (`user_id`),
  INDEX `idx_order_no` (`order_no`),
  INDEX `idx_status` (`status`),
  INDEX `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- =====================================================
-- 12. 优惠券表
-- =====================================================
CREATE TABLE `coupons` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL COMMENT '券名称',
  `type` VARCHAR(20) COMMENT '类型: attraction/hotel/restaurant/all',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '优惠金额',
  `min_amount` DECIMAL(10,2) DEFAULT 0 COMMENT '满减门槛',
  `valid_days` INT COMMENT '有效天数',
  `start_time` DATETIME COMMENT '开始时间',
  `end_time` DATETIME COMMENT '结束时间',
  `total_count` INT COMMENT '总数量',
  `remain_count` INT COMMENT '剩余数量',
  `description` VARCHAR(500) COMMENT '描述',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='优惠券表';

-- =====================================================
-- 13. 用户优惠券表
-- =====================================================
CREATE TABLE `user_coupons` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `coupon_id` BIGINT NOT NULL COMMENT '优惠券ID',
  `order_id` BIGINT COMMENT '使用的订单ID',
  `status` VARCHAR(20) DEFAULT 'unused' COMMENT '状态: unused/used/expired',
  `receive_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '领取时间',
  `use_time` DATETIME COMMENT '使用时间',
  `expire_time` DATETIME COMMENT '过期时间',
  INDEX `idx_user` (`user_id`),
  INDEX `idx_coupon` (`coupon_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户优惠券表';

-- =====================================================
-- 14. 收藏表
-- =====================================================
CREATE TABLE `favorites` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `type` VARCHAR(20) NOT NULL COMMENT '类型: attraction/hotel/restaurant',
  `item_id` BIGINT NOT NULL COMMENT '商品ID',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uk_user_item` (`user_id`, `type`, `item_id`),
  INDEX `idx_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收藏表';

-- =====================================================
-- 15. 行程表
-- =====================================================
CREATE TABLE `trips` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `name` VARCHAR(100) NOT NULL COMMENT '行程名称',
  `start_date` DATE COMMENT '开始日期',
  `end_date` DATE COMMENT '结束日期',
  `days` INT COMMENT '天数',
  `cover_image` VARCHAR(500) COMMENT '封面图',
  `items` JSON COMMENT '行程安排',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='行程表';

-- =====================================================
-- 16. 评价表
-- =====================================================
CREATE TABLE `reviews` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `type` VARCHAR(20) NOT NULL COMMENT '类型',
  `item_id` BIGINT NOT NULL COMMENT '商品ID',
  `order_id` BIGINT COMMENT '订单ID',
  `rating` TINYINT NOT NULL COMMENT '评分 1-5',
  `content` TEXT COMMENT '评价内容',
  `images` JSON COMMENT '评价图片',
  `reply` TEXT COMMENT '商家回复',
  `reply_time` DATETIME COMMENT '回复时间',
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_user` (`user_id`),
  INDEX `idx_item` (`item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评价表';

-- =====================================================
-- 17. 轮播图/广告表
-- =====================================================
CREATE TABLE `banners` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `title` VARCHAR(100) COMMENT '标题',
  `image` VARCHAR(500) NOT NULL COMMENT '图片URL',
  `link_type` VARCHAR(20) COMMENT '链接类型',
  `link_value` VARCHAR(200) COMMENT '链接值',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='轮播图表';

-- =====================================================
-- 18. 公告表
-- =====================================================
CREATE TABLE `announcements` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `title` VARCHAR(200) NOT NULL COMMENT '标题',
  `content` TEXT COMMENT '内容',
  `type` VARCHAR(20) COMMENT '类型',
  `status` TINYINT DEFAULT 1,
  `publish_time` DATETIME COMMENT '发布时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='公告表';

-- =====================================================
-- 19. 操作日志表
-- =====================================================
CREATE TABLE `logs` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `admin_id` BIGINT COMMENT '管理员ID',
  `username` VARCHAR(50) COMMENT '用户名',
  `action` VARCHAR(100) COMMENT '操作',
  `method` VARCHAR(10) COMMENT '请求方法',
  `url` VARCHAR(500) COMMENT '请求URL',
  `params` TEXT COMMENT '请求参数',
  `ip` VARCHAR(50) COMMENT 'IP地址',
  `user_agent` VARCHAR(500) COMMENT 'User-Agent',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_admin` (`admin_id`),
  INDEX `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- =====================================================
-- 20. 初始化数据
-- =====================================================

-- 插入默认管理员 (密码: admin123)
INSERT INTO `admins` (`username`, `password`, `realname`, `role_id`, `status`) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6Z5E', '系统管理员', 1, 1);

-- 插入超级管理员角色
INSERT INTO `roles` (`name`, `code`, `description`) VALUES
('超级管理员', 'super_admin', '拥有所有权限'),
('运营管理员', 'operator', '运营相关权限');

-- 插入景点数据
INSERT INTO `attractions` (`name`, `location`, `latitude`, `longitude`, `rating`, `price`, `open_time`, `images`, `tags`, `status`) VALUES
('故宫博物院', '北京市东城区景山前街4号', 39.91652700, 116.39712800, 4.8, 60.00, '08:30-17:00', '["/uploads/images/attractions/gugong.jpg"]', '["历史", "文化", "世界遗产"]', 1),
('八达岭长城', '北京市延庆区八达岭镇', 40.45516200, 116.56038300, 4.7, 40.00, '06:30-19:00', '["/uploads/images/attractions/greatwall.jpg"]', '["历史", "自然", "世界遗产"]', 1),
('颐和园', '北京市海淀区新建宫门路19号', 39.99959400, 116.27532100, 4.6, 30.00, '06:00-20:00', '["/uploads/images/attractions/summerpalace.jpg"]', '["园林", "历史"]', 1),
('天坛公园', '北京市东城区天坛路甲1号', 39.88255800, 116.41064300, 4.5, 15.00, '06:00-21:00', '["/uploads/images/attractions/tiantan.jpg"]', '["历史", "建筑"]', 1);

-- 插入酒店数据
INSERT INTO `hotels` (`name`, `location`, `latitude`, `longitude`, `star`, `rating`, `price`, `images`, `tags`, `status`) VALUES
('北京王府半岛酒店', '北京市东城区金宝街8号', 39.91700000, 116.41400000, 5, 4.9, 2580.00, '["/uploads/images/hotels/hotel1.jpg"]', '["豪华", "市中心"]', 1),
('北京国际饭店', '北京市东城区建国门内大街9号', 39.90900000, 116.43500000, 5, 4.7, 980.00, '["/uploads/images/hotels/hotel2.jpg"]', '["商务", "五星"]', 1),
('如家酒店', '北京市东城区前门东大街16号', 39.90400000, 116.40700000, 3, 4.3, 320.00, '["/uploads/images/hotels/hotel4.jpg"]', '["经济", "快捷"]', 1);

-- 插入餐厅数据
INSERT INTO `restaurants` (`name`, `cuisine`, `location`, `latitude`, `longitude`, `rating`, `price`, `open_time`, `images`, `tags`, `status`) VALUES
('全聚德烤鸭店', '京菜', '北京市东城区前门大街30号', 39.90400000, 116.40700000, 4.6, 200.00, '10:30-22:00', '["/uploads/images/restaurants/food1.jpg"]', '["烤鸭", "老字号"]', 1),
('东来顺饭庄', '火锅', '北京市东城区王府井大街198号', 39.91500000, 116.41200000, 4.5, 150.00, '10:00-22:00', '["/uploads/images/restaurants/food2.jpg"]', '["涮羊肉", "老字号"]', 1),
('北京炸酱面馆', '面食', '北京市东城区簋街24号', 39.92500000, 116.42000000, 4.4, 50.00, '08:00-21:00', '["/uploads/images/restaurants/food3.jpg"]', '["炸酱面", "北京小吃"]', 1);

-- 插入优惠券数据
INSERT INTO `coupons` (`name`, `type`, `amount`, `min_amount`, `valid_days`, `total_count`, `remain_count`, `status`) VALUES
('新人专享券', 'all', 10.00, 50.00, 30, 1000, 800, 1),
('景点门票券', 'attraction', 5.00, 0.00, 7, 500, 300, 1),
('酒店满减券', 'hotel', 50.00, 500.00, 15, 300, 200, 1);

-- 插入轮播图数据
INSERT INTO `banners` (`title`, `image`, `link_type`, `link_value`, `sort`, `status`) VALUES
('热门景点推荐', '/uploads/images/banners/banner1.jpg', 'attraction', '1', 1, 1),
('精选酒店', '/uploads/images/banners/banner2.jpg', 'hotel', '1', 2, 1),
('美食推荐', '/uploads/images/banners/banner3.jpg', 'restaurant', '1', 3, 1);

-- =====================================================
-- 21. 核销记录表
-- =====================================================
CREATE TABLE IF NOT EXISTS erify_logs (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT NOT NULL COMMENT '订单ID',
  order_no VARCHAR(32) NOT NULL COMMENT '订单号',
  erify_code VARCHAR(20) NOT NULL COMMENT '核销码',
  operator_id BIGINT DEFAULT NULL COMMENT '操作员ID',
  operator_name VARCHAR(100) DEFAULT '' COMMENT '操作员名称',
  
esult VARCHAR(50) DEFAULT '' COMMENT '结果: success/fail',
  ail_reason VARCHAR(200) DEFAULT '' COMMENT '失败原因',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_order_id (order_id),
  INDEX idx_verify_code (erify_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='核销记录表';

-- =====================================================
-- 22. 核销员表
-- =====================================================
CREATE TABLE IF NOT EXISTS erify_staff (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  
ame VARCHAR(50) NOT NULL COMMENT '姓名',
  phone VARCHAR(20) NOT NULL COMMENT '手机号',
  code VARCHAR(20) DEFAULT '' COMMENT '工号',
  status TINYINT DEFAULT 1 COMMENT '状态: 0禁用 1正常',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='核销员表';

-- =====================================================
-- 初始化核销员数据
-- =====================================================
INSERT INTO erify_staff (
ame, phone, code, status) VALUES
('张伟', '13800138001', 'V001', 1),
('李娜', '13800138002', 'V002', 1),
('王强', '13800138003', 'V003', 1);
