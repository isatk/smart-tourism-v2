-- ============================================
-- 智慧旅游综合服务平台 - 模块通知相关表
-- 日期: 2026-03-29
-- Issue 4 Fix: 订单状态变更模块同步所需表结构
-- ============================================

-- 1. 模块通知日志表
CREATE TABLE IF NOT EXISTS `module_notifications` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '通知ID',
  `module` VARCHAR(50) NOT NULL COMMENT '目标模块: distribution/user/inventory',
  `event` VARCHAR(50) NOT NULL COMMENT '事件类型: orderPaid/orderCancelled/refundCommission',
  `order_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '关联订单ID',
  `user_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '关联用户ID',
  `data` TEXT COMMENT '通知数据(JSON)',
  `status` VARCHAR(20) DEFAULT 'pending' COMMENT '状态: pending/sent/completed/failed',
  `error` VARCHAR(500) DEFAULT NULL COMMENT '错误信息',
  `retry_count` INT DEFAULT 0 COMMENT '重试次数',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_module` (`module`),
  KEY `idx_event` (`event`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='模块通知日志表';

-- 2. 用户行为日志表
CREATE TABLE IF NOT EXISTS `user_action_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `action` VARCHAR(50) NOT NULL COMMENT '行为类型: login/logout/consume/cancel/refund',
  `target_type` VARCHAR(20) DEFAULT NULL COMMENT '目标类型: order/product/coupon',
  `target_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '目标ID',
  `amount` DECIMAL(10, 2) DEFAULT 0.00 COMMENT '涉及金额',
  `ip` VARCHAR(45) DEFAULT NULL COMMENT 'IP地址',
  `user_agent` VARCHAR(500) DEFAULT NULL COMMENT '浏览器信息',
  `remark` VARCHAR(500) DEFAULT NULL COMMENT '备注',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_action` (`action`),
  KEY `idx_target` (`target_type`, `target_id`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户行为日志表';

-- 3. 用户表添加索引（如果不存在）
-- ALTER TABLE `users` ADD INDEX `idx_phone` (`phone`);
-- ALTER TABLE `users` ADD INDEX `idx_status` (`status`);

-- 4. 分销关系表添加索引（如果不存在）
-- ALTER TABLE `distribution_relations` ADD INDEX `idx_user_id` (`user_id`);
-- ALTER TABLE `distribution_relations` ADD INDEX `idx_inviter_id` (`inviter_id`);
-- ALTER TABLE `distribution_relations` ADD INDEX `idx_level1` (`level1_inviter_id`);
