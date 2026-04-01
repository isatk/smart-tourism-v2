-- ================================================
-- 智慧旅游项目 数据库表结构设计
-- 数据库: tourist_db
-- ================================================

CREATE DATABASE IF NOT EXISTS `tourist_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `tourist_db`;

-- -----------------------------------------------
-- 1. 用户表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `openid` VARCHAR(64) DEFAULT NULL COMMENT '微信openid',
  `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
  `password` VARCHAR(255) DEFAULT NULL COMMENT '密码(bcrypt)',
  `nickname` VARCHAR(100) DEFAULT '' COMMENT '昵称',
  `avatar` VARCHAR(500) DEFAULT '' COMMENT '头像',
  `gender` TINYINT DEFAULT 0 COMMENT '性别 0未知 1男 2女',
  `balance` DECIMAL(10,2) DEFAULT 0.00 COMMENT '余额',
  `points` INT DEFAULT 0 COMMENT '积分',
  `status` TINYINT DEFAULT 1 COMMENT '状态 1正常 0禁用',
  `last_login_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_phone` (`phone`),
  INDEX `idx_openid` (`openid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- -----------------------------------------------
-- 2. 景点表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `attractions` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '景点名称',
  `location` VARCHAR(300) DEFAULT '' COMMENT '地址',
  `latitude` DECIMAL(10,8) DEFAULT 0 COMMENT '纬度',
  `longitude` DECIMAL(11,8) DEFAULT 0 COMMENT '经度',
  `rating` DECIMAL(2,1) DEFAULT 5.0 COMMENT '评分',
  `reviews` INT DEFAULT 0 COMMENT '评论数',
  `price` DECIMAL(10,2) DEFAULT 0.00 COMMENT '起价',
  `open_time` VARCHAR(100) DEFAULT '' COMMENT '开放时间',
  `description` TEXT COMMENT '简介',
  `tags` JSON DEFAULT NULL COMMENT '标签 ["历史","文化"]',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `images` JSON DEFAULT NULL COMMENT '图片列表',
  `facilities` JSON DEFAULT NULL COMMENT '设施服务',
  `notice` TEXT COMMENT '游览须知',
  `status` VARCHAR(20) DEFAULT 'active' COMMENT '状态 active/inactive',
  `sort` INT DEFAULT 0,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_status` (`status`),
  INDEX `idx_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='景点表';

-- -----------------------------------------------
-- 3. 景点票种表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `ticket_types` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `attraction_id` BIGINT NOT NULL COMMENT '景点ID',
  `name` VARCHAR(100) NOT NULL COMMENT '票种名称',
  `price` DECIMAL(10,2) NOT NULL COMMENT '价格',
  `original_price` DECIMAL(10,2) DEFAULT NULL COMMENT '原价',
  `stock` INT DEFAULT -1 COMMENT '库存 -1不限量',
  `valid_days` INT DEFAULT 1 COMMENT '有效期天数',
  `description` VARCHAR(500) DEFAULT '' COMMENT '说明',
  `refundable` TINYINT DEFAULT 1 COMMENT '是否可退 1可退 0不可退',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_attraction_id` (`attraction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='景点票种表';

-- -----------------------------------------------
-- 4. 酒店表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `hotels` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '酒店名称',
  `location` VARCHAR(300) DEFAULT '' COMMENT '地址',
  `latitude` DECIMAL(10,8) DEFAULT 0 COMMENT '纬度',
  `longitude` DECIMAL(11,8) DEFAULT 0 COMMENT '经度',
  `star` TINYINT DEFAULT 3 COMMENT '星级 1-5',
  `rating` DECIMAL(2,1) DEFAULT 5.0 COMMENT '评分',
  `reviews` INT DEFAULT 0 COMMENT '评论数',
  `price` DECIMAL(10,2) DEFAULT 0.00 COMMENT '起价',
  `description` TEXT COMMENT '简介',
  `tags` JSON DEFAULT NULL COMMENT '标签',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `facilities` JSON DEFAULT NULL COMMENT '设施',
  `services` JSON DEFAULT NULL COMMENT '服务',
  `images` JSON DEFAULT NULL COMMENT '图片列表',
  `status` VARCHAR(20) DEFAULT 'active' COMMENT '状态',
  `sort` INT DEFAULT 0,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='酒店表';

-- -----------------------------------------------
-- 5. 酒店房型表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `room_types` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `hotel_id` BIGINT NOT NULL COMMENT '酒店ID',
  `name` VARCHAR(100) NOT NULL COMMENT '房型名称',
  `price` DECIMAL(10,2) NOT NULL COMMENT '价格/晚',
  `original_price` DECIMAL(10,2) DEFAULT NULL COMMENT '原价',
  `stock` INT DEFAULT -1 COMMENT '库存 -1不限量',
  `area` VARCHAR(50) DEFAULT '' COMMENT '面积',
  `bed_type` VARCHAR(50) DEFAULT '' COMMENT '床型',
  `max_guests` INT DEFAULT 2 COMMENT '最大入住人数',
  `facilities` JSON DEFAULT NULL COMMENT '房间设施',
  `images` JSON DEFAULT NULL COMMENT '图片',
  `description` VARCHAR(500) DEFAULT '' COMMENT '说明',
  `refundable` TINYINT DEFAULT 1 COMMENT '是否可退',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_hotel_id` (`hotel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utfmb4 COMMENT='酒店房型表';

-- -----------------------------------------------
-- 6. 餐厅表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `restaurants` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '餐厅名称',
  `cuisine` VARCHAR(50) DEFAULT '' COMMENT '菜系',
  `location` VARCHAR(300) DEFAULT '' COMMENT '地址',
  `latitude` DECIMAL(10,8) DEFAULT 0 COMMENT '纬度',
  `longitude` DECIMAL(11,8) DEFAULT 0 COMMENT '经度',
  `rating` DECIMAL(2,1) DEFAULT 5.0 COMMENT '评分',
  `reviews` INT DEFAULT 0 COMMENT '评论数',
  `price` DECIMAL(10,2) DEFAULT 0.00 COMMENT '人均价格',
  `open_time` VARCHAR(100) DEFAULT '' COMMENT '营业时间',
  `description` TEXT COMMENT '简介',
  `tags` JSON DEFAULT NULL COMMENT '标签',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `features` JSON DEFAULT NULL COMMENT '特色',
  `images` JSON DEFAULT NULL COMMENT '图片列表',
  `status` VARCHAR(20) DEFAULT 'active' COMMENT '状态',
  `sort` INT DEFAULT 0,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='餐厅表';

-- -----------------------------------------------
-- 7. 菜单表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `menu_items` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `restaurant_id` BIGINT NOT NULL COMMENT '餐厅ID',
  `category` VARCHAR(50) DEFAULT '' COMMENT '分类 如"招牌菜"',
  `name` VARCHAR(200) NOT NULL COMMENT '菜品名称',
  `price` DECIMAL(10,2) NOT NULL COMMENT '价格',
  `original_price` DECIMAL(10,2) DEFAULT NULL COMMENT '原价',
  `image` VARCHAR(500) DEFAULT '' COMMENT '图片',
  `description` VARCHAR(500) DEFAULT '' COMMENT '描述',
  `sales` INT DEFAULT 0 COMMENT '销量',
  `status` TINYINT DEFAULT 1 COMMENT '状态 1上架 0下架',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_restaurant_id` (`restaurant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜单表';

-- -----------------------------------------------
-- 8. 订单表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `orders` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `order_no` VARCHAR(32) UNIQUE NOT NULL COMMENT '订单号',
  `user_id` BIGINT DEFAULT NULL COMMENT '用户ID',
  `type` VARCHAR(20) NOT NULL COMMENT '类型 ticket/hotel/restaurant',
  `item_id` BIGINT NOT NULL COMMENT '关联项目ID',
  `item_name` VARCHAR(200) DEFAULT '' COMMENT '项目名称',
  `item_image` VARCHAR(500) DEFAULT '' COMMENT '项目图片',
  `quantity` INT DEFAULT 1 COMMENT '数量',
  `unit_price` DECIMAL(10,2) DEFAULT 0.00 COMMENT '单价',
  `total_price` DECIMAL(10,2) DEFAULT 0.00 COMMENT '总价',
  `actual_price` DECIMAL(10,2) DEFAULT 0.00 COMMENT '实付金额',
  `visit_date` DATE DEFAULT NULL COMMENT '游玩/入住日期',
  `check_in_date` DATE DEFAULT NULL COMMENT '入住日期',
  `check_out_date` DATE DEFAULT NULL COMMENT '退房日期',
  `contact_name` VARCHAR(50) DEFAULT '' COMMENT '联系人',
  `contact_phone` VARCHAR(20) DEFAULT '' COMMENT '联系电话',
  `verify_code` VARCHAR(20) DEFAULT '' COMMENT '核销码',
  `verify_time` DATETIME DEFAULT NULL COMMENT '核销时间',
  `status` VARCHAR(20) DEFAULT 'pending' COMMENT '状态 pending/paid/cancelled/used/refunded',
  `pay_time` DATETIME DEFAULT NULL COMMENT '支付时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_order_no` (`order_no`),
  INDEX `idx_verify_code` (`verify_code`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- -----------------------------------------------
-- 9. 核销记录表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `verify_logs` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL COMMENT '订单ID',
  `order_no` VARCHAR(32) NOT NULL COMMENT '订单号',
  `verify_code` VARCHAR(20) NOT NULL COMMENT '核销码',
  `operator_id` BIGINT DEFAULT NULL COMMENT '操作员ID',
  `operator_name` VARCHAR(100) DEFAULT '' COMMENT '操作员名称',
  `result` VARCHAR(50) DEFAULT '' COMMENT '结果 success/fail',
  `fail_reason` VARCHAR(200) DEFAULT '' COMMENT '失败原因',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_order_id` (`order_id`),
  INDEX `idx_verify_code` (`verify_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='核销记录表';

-- -----------------------------------------------
-- 10. 管理员表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `admins` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `username` VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名',
  `password` VARCHAR(255) NOT NULL COMMENT '密码',
  `realname` VARCHAR(50) DEFAULT '' COMMENT '真实姓名',
  `phone` VARCHAR(20) DEFAULT '' COMMENT '手机号',
  `email` VARCHAR(100) DEFAULT '' COMMENT '邮箱',
  `avatar` VARCHAR(500) DEFAULT '' COMMENT '头像',
  `role_id` BIGINT DEFAULT NULL COMMENT '角色ID',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `last_login_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';

-- -----------------------------------------------
-- 11. 轮播图表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `banners` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `title` VARCHAR(100) DEFAULT '' COMMENT '标题',
  `image` VARCHAR(500) NOT NULL COMMENT '图片URL',
  `link_type` VARCHAR(20) DEFAULT '' COMMENT '跳转类型 attraction/hotel/restaurant/url',
  `link_value` VARCHAR(200) DEFAULT '' COMMENT '跳转值',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='轮播图表';

-- -----------------------------------------------
-- 12. 优惠券表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `coupons` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL COMMENT '优惠券名称',
  `type` VARCHAR(20) DEFAULT 'all' COMMENT '可用类型 all/attraction/hotel/restaurant',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '优惠金额',
  `min_amount` DECIMAL(10,2) DEFAULT 0.00 COMMENT '满减门槛',
  `valid_days` INT DEFAULT 30 COMMENT '领取后有效期天数',
  `total_count` INT DEFAULT 0 COMMENT '发放总量',
  `remain_count` INT DEFAULT 0 COMMENT '剩余数量',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='优惠券表';

-- -----------------------------------------------
-- 13. 用户优惠券表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `user_coupons` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `coupon_id` BIGINT NOT NULL COMMENT '优惠券ID',
  `order_id` BIGINT DEFAULT NULL COMMENT '使用订单ID',
  `status` VARCHAR(20) DEFAULT 'unused' COMMENT '状态 unused/used/expired',
  `receive_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '领取时间',
  `use_time` DATETIME DEFAULT NULL COMMENT '使用时间',
  `expire_time` DATETIME DEFAULT NULL COMMENT '过期时间',
  INDEX `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户优惠券表';

-- -----------------------------------------------
-- 14. 热门推荐表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `hot_attractions` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `item_id` BIGINT NOT NULL,
  `sort` INT DEFAULT 0,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `hot_hotels` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `item_id` BIGINT NOT NULL,
  `sort` INT DEFAULT 0,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `hot_restaurants` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `item_id` BIGINT NOT NULL,
  `sort` INT DEFAULT 0,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------------
-- 15. 商家用户表（商家端用户）
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `business_users` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `username` VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名',
  `password` VARCHAR(255) NOT NULL COMMENT '密码(bcrypt)',
  `realname` VARCHAR(50) DEFAULT '' COMMENT '真实姓名',
  `phone` VARCHAR(20) DEFAULT '' COMMENT '手机号',
  `type` VARCHAR(20) NOT NULL COMMENT '类型: platform_admin/scenic_spot/hotel/restaurant',
  `business_id` BIGINT DEFAULT NULL COMMENT '关联商家ID（景区/酒店/餐厅ID）',
  `business_name` VARCHAR(200) DEFAULT '' COMMENT '商家名称（冗余便于显示）',
  `status` TINYINT DEFAULT 1 COMMENT '状态 1正常 0禁用',
  `last_login_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_username` (`username`),
  INDEX `idx_type` (`type`),
  INDEX `idx_business_id` (`business_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商家用户表';

-- -----------------------------------------------
-- 16. 角色表（含商家端角色）
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `roles` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL COMMENT '角色名称',
  `code` VARCHAR(50) UNIQUE NOT NULL COMMENT '角色代码',
  `type` VARCHAR(20) DEFAULT 'system' COMMENT '角色类型: system系统/business商家',
  `description` VARCHAR(255) DEFAULT '' COMMENT '描述',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

-- -----------------------------------------------
-- 17. 权限表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `permissions` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL COMMENT '权限名称',
  `code` VARCHAR(100) UNIQUE NOT NULL COMMENT '权限代码',
  `type` VARCHAR(20) DEFAULT 'business' COMMENT '权限类型: business商家/system系统',
  `category` VARCHAR(50) DEFAULT '' COMMENT '所属模块',
  `description` VARCHAR(255) DEFAULT '' COMMENT '描述',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='权限表';

-- -----------------------------------------------
-- 18. 角色权限关联表
-- -----------------------------------------------
CREATE TABLE IF NOT EXISTS `role_permissions` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `role_id` BIGINT NOT NULL COMMENT '角色ID',
  `permission_id` BIGINT NOT NULL COMMENT '权限ID',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uk_role_permission` (`role_id`, `permission_id`),
  INDEX `idx_role_id` (`role_id`),
  INDEX `idx_permission_id` (`permission_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色权限关联表';
