-- ============================================
-- 智慧旅游综合服务平台 - 完整数据库迁移脚本
-- 日期: 2026-03-29
-- 版本: v1.0
-- 说明: 包含所有中危问题修复所需的表结构
-- ============================================

-- ==================== 商户相关表 ====================

-- 1. 商户主表
CREATE TABLE IF NOT EXISTS `merchants` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '商户ID',
  `name` VARCHAR(200) NOT NULL COMMENT '商户名称',
  `type` VARCHAR(20) NOT NULL COMMENT '商户类型',
  `logo` VARCHAR(500) DEFAULT NULL,
  `banner` VARCHAR(500) DEFAULT NULL,
  `contact_name` VARCHAR(50) DEFAULT NULL,
  `contact_phone` VARCHAR(20) DEFAULT NULL,
  `contact_email` VARCHAR(100) DEFAULT NULL,
  `province` VARCHAR(50) DEFAULT NULL,
  `city` VARCHAR(50) DEFAULT NULL,
  `district` VARCHAR(50) DEFAULT NULL,
  `address` VARCHAR(500) DEFAULT NULL,
  `longitude` DECIMAL(10, 6) DEFAULT NULL,
  `latitude` DECIMAL(10, 6) DEFAULT NULL,
  `license_no` VARCHAR(50) DEFAULT NULL,
  `license_img` VARCHAR(500) DEFAULT NULL,
  `bank_name` VARCHAR(100) DEFAULT NULL,
  `bank_branch` VARCHAR(200) DEFAULT NULL,
  `bank_account` VARCHAR(50) DEFAULT NULL,
  `bank_username` VARCHAR(100) DEFAULT NULL,
  `settlement_type` TINYINT DEFAULT 1,
  `settlement_rate` DECIMAL(4, 4) DEFAULT 0.0025,
  `min_withdraw` DECIMAL(10, 2) DEFAULT 100.00,
  `balance` DECIMAL(12, 2) DEFAULT 0.00,
  `total_income` DECIMAL(12, 2) DEFAULT 0.00,
  `total_withdraw` DECIMAL(12, 2) DEFAULT 0.00,
  `status` TINYINT DEFAULT 0 COMMENT '0待审核 1正常 2禁用 3拒绝',
  `reject_reason` VARCHAR(500) DEFAULT NULL,
  `login_count` INT DEFAULT 0,
  `last_login_time` DATETIME DEFAULT NULL,
  `last_login_ip` VARCHAR(45) DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商户表';

-- 2. 商户操作日志表
CREATE TABLE IF NOT EXISTS `merchant_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `merchant_id` BIGINT UNSIGNED DEFAULT NULL,
  `operator_id` BIGINT UNSIGNED DEFAULT NULL,
  `operator_name` VARCHAR(50) DEFAULT NULL,
  `action` VARCHAR(50) NOT NULL,
  `content` VARCHAR(1000) DEFAULT NULL,
  `ip` VARCHAR(45) DEFAULT NULL,
  `user_agent` VARCHAR(500) DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_merchant_id` (`merchant_id`),
  KEY `idx_action` (`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商户操作日志表';

-- ==================== 退款相关表 ====================

-- 3. 退款申请表
CREATE TABLE IF NOT EXISTS `refund_requests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED DEFAULT NULL,
  `amount` DECIMAL(10, 2) NOT NULL,
  `reason` VARCHAR(500) DEFAULT NULL,
  `status` VARCHAR(20) DEFAULT 'pending',
  `admin_id` BIGINT UNSIGNED DEFAULT NULL,
  `admin_remark` VARCHAR(500) DEFAULT NULL,
  `process_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退款申请表';

-- ==================== 提现相关表 ====================

-- 4. 提现申请表（商户端）
CREATE TABLE IF NOT EXISTS `withdraw_requests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `merchant_id` BIGINT UNSIGNED NOT NULL,
  `amount` DECIMAL(10, 2) NOT NULL,
  `fee` DECIMAL(10, 2) DEFAULT 0.00,
  `actual_amount` DECIMAL(10, 2) NOT NULL,
  `bank_name` VARCHAR(100) DEFAULT NULL,
  `bank_account` VARCHAR(50) DEFAULT NULL,
  `bank_username` VARCHAR(100) DEFAULT NULL,
  `status` TINYINT DEFAULT 0,
  `remark` VARCHAR(500) DEFAULT NULL,
  `admin_id` BIGINT UNSIGNED DEFAULT NULL,
  `process_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_merchant_id` (`merchant_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商户提现申请表';

-- 5. 结算记录表
CREATE TABLE IF NOT EXISTS `settlement_records` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `merchant_id` BIGINT UNSIGNED NOT NULL,
  `order_amount` DECIMAL(10, 2) NOT NULL,
  `platform_fee` DECIMAL(10, 2) DEFAULT 0.00,
  `merchant_amount` DECIMAL(10, 2) NOT NULL,
  `status` TINYINT DEFAULT 0,
  `settle_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_merchant_id` (`merchant_id`),
  KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='结算记录表';

-- ==================== 核销相关表 ====================

-- 6. 核销日志表
CREATE TABLE IF NOT EXISTS `verify_logs` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `order_id` BIGINT DEFAULT NULL,
  `order_no` VARCHAR(32) DEFAULT NULL,
  `verify_code` VARCHAR(20) DEFAULT NULL,
  `operator_id` BIGINT DEFAULT NULL,
  `operator_name` VARCHAR(100) DEFAULT NULL,
  `verify_way` VARCHAR(20) DEFAULT NULL,
  `result` VARCHAR(50) DEFAULT NULL,
  `remark` VARCHAR(200) DEFAULT NULL,
  `fail_reason` VARCHAR(200) DEFAULT NULL,
  `verify_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_order_id` (`order_id`),
  INDEX `idx_verify_code` (`verify_code`),
  INDEX `idx_operator_id` (`operator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='核销日志表';

-- ==================== 分销相关表 ====================

-- 7. 分销关系表
CREATE TABLE IF NOT EXISTS `distribution_relations` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `inviter_id` BIGINT UNSIGNED DEFAULT NULL,
  `level1_inviter_id` BIGINT UNSIGNED DEFAULT NULL,
  `level2_inviter_id` BIGINT UNSIGNED DEFAULT NULL,
  `level3_inviter_id` BIGINT UNSIGNED DEFAULT NULL,
  `invite_code` VARCHAR(20) DEFAULT NULL,
  `status` VARCHAR(20) DEFAULT 'active',
  `bind_time` DATETIME DEFAULT NULL,
  `cancel_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  UNIQUE KEY `uk_invite_code` (`invite_code`),
  KEY `idx_inviter_id` (`inviter_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分销关系表';

-- 8. 佣金记录表
CREATE TABLE IF NOT EXISTS `commissions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `level` TINYINT NOT NULL,
  `rate` DECIMAL(5,4) NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `status` VARCHAR(20) DEFAULT 'pending',
  `remark` VARCHAR(500) DEFAULT NULL,
  `confirm_time` DATETIME DEFAULT NULL,
  `withdraw_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='佣金记录表';

-- 9. 佣金提现申请表
CREATE TABLE IF NOT EXISTS `commission_withdrawals` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `fee` DECIMAL(10,2) DEFAULT 0.00,
  `actual_amount` DECIMAL(10,2) NOT NULL,
  `withdraw_type` VARCHAR(20) DEFAULT 'alipay',
  `account` VARCHAR(100) DEFAULT NULL,
  `account_name` VARCHAR(50) DEFAULT NULL,
  `status` VARCHAR(20) DEFAULT 'pending',
  `admin_id` BIGINT UNSIGNED DEFAULT NULL,
  `admin_remark` VARCHAR(500) DEFAULT NULL,
  `process_time` DATETIME DEFAULT NULL,
  `apply_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='佣金提现申请表';

-- 10. 佣金追偿日志表
CREATE TABLE IF NOT EXISTS `commission_recovery_log` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `commission_id` BIGINT UNSIGNED NOT NULL,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `reason` VARCHAR(100) NOT NULL,
  `operator_id` BIGINT UNSIGNED DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_commission_id` (`commission_id`),
  KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='佣金追偿日志表';

-- ==================== 为现有表添加字段 ====================

-- 11. orders表添加merchant_id
-- ALTER TABLE `orders` ADD COLUMN `merchant_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '商户ID' AFTER `user_id`;
-- ALTER TABLE `orders` ADD INDEX `idx_merchant_id` (`merchant_id`);

-- 12. users表添加invite_code
-- ALTER TABLE `users` ADD COLUMN `invite_code` VARCHAR(20) DEFAULT NULL COMMENT '用户邀请码' AFTER `status`;
-- CREATE UNIQUE INDEX `uk_invite_code` ON `users` (`invite_code`);

-- 13. refund_requests表添加admin相关字段（如果没有）
-- ALTER TABLE `refund_requests` ADD COLUMN `admin_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '处理管理员ID' AFTER `user_id`;
-- ALTER TABLE `refund_requests` ADD COLUMN `admin_remark` VARCHAR(500) DEFAULT NULL COMMENT '处理备注' AFTER `status`;
-- ALTER TABLE `refund_requests` ADD COLUMN `process_time` DATETIME DEFAULT NULL COMMENT '处理时间' AFTER `admin_remark`;

-- ==================== 数据初始化 ====================

-- 初始化示例商户（可选）
-- INSERT INTO `merchants` (`name`, `type`, `contact_name`, `contact_phone`, `status`, `create_time`) VALUES
-- ('平台自营', 'platform_admin', '平台管理员', '4001234567', 1, NOW());

-- 设置用户邀请码（生成随机6位码）
-- UPDATE users SET invite_code = CONCAT('I', LPAD(id, 5, '0')) WHERE invite_code IS NULL;
