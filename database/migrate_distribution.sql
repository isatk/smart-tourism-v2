-- ============================================
-- 智慧旅游综合服务平台 - 分销佣金表
-- 日期: 2026-03-29
-- Issue 4 Fix: 分销佣金模块所需表结构
-- ============================================

-- 1. 分销关系表
CREATE TABLE IF NOT EXISTS `distribution_relations` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '关系ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID（下级）',
  `inviter_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '直接邀请人ID',
  `level1_inviter_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '一级邀请人ID',
  `level2_inviter_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '二级邀请人ID',
  `level3_inviter_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '三级邀请人ID',
  `invite_code` VARCHAR(20) DEFAULT NULL COMMENT '用户专属邀请码',
  `status` VARCHAR(20) DEFAULT 'active' COMMENT '关系状态: active/inactive/cancelled',
  `bind_time` DATETIME DEFAULT NULL COMMENT '绑定时间',
  `cancel_time` DATETIME DEFAULT NULL COMMENT '取消时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  UNIQUE KEY `uk_invite_code` (`invite_code`),
  KEY `idx_inviter_id` (`inviter_id`),
  KEY `idx_level1` (`level1_inviter_id`),
  KEY `idx_level2` (`level2_inviter_id`),
  KEY `idx_level3` (`level3_inviter_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分销关系表';

-- 2. 佣金记录表
CREATE TABLE IF NOT EXISTS `commissions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '佣金ID',
  `order_id` BIGINT UNSIGNED NOT NULL COMMENT '订单ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '获得佣金的用户ID',
  `level` TINYINT NOT NULL COMMENT '分销层级: 1/2/3',
  `rate` DECIMAL(5,4) NOT NULL COMMENT '佣金比例',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '佣金金额',
  `status` VARCHAR(20) DEFAULT 'pending' COMMENT '状态: pending/confirmed/withdrawn/withdrawing/frozen/cancelled',
  `remark` VARCHAR(500) DEFAULT NULL COMMENT '备注',
  `confirm_time` DATETIME DEFAULT NULL COMMENT '确认时间',
  `withdraw_time` DATETIME DEFAULT NULL COMMENT '提现时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_status` (`status`),
  KEY `idx_level` (`level`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='佣金记录表';

-- 3. 佣金提现申请表
CREATE TABLE IF NOT EXISTS `commission_withdrawals` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '提现ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '提现金额',
  `fee` DECIMAL(10,2) DEFAULT 0.00 COMMENT '手续费',
  `actual_amount` DECIMAL(10,2) NOT NULL COMMENT '实际到账金额',
  `withdraw_type` VARCHAR(20) DEFAULT 'alipay' COMMENT '提现方式: alipay/wechat/bank',
  `account` VARCHAR(100) DEFAULT NULL COMMENT '收款账户',
  `account_name` VARCHAR(50) DEFAULT NULL COMMENT '收款人姓名',
  `status` VARCHAR(20) DEFAULT 'pending' COMMENT '状态: pending/processed/rejected/cancelled',
  `admin_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '处理管理员ID',
  `admin_remark` VARCHAR(500) DEFAULT NULL COMMENT '管理员备注',
  `process_time` DATETIME DEFAULT NULL COMMENT '处理时间',
  `apply_time` DATETIME DEFAULT NULL COMMENT '申请时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='佣金提现申请表';

-- 4. 佣金追偿日志表
CREATE TABLE IF NOT EXISTS `commission_recovery_log` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `commission_id` BIGINT UNSIGNED NOT NULL COMMENT '佣金ID',
  `order_id` BIGINT UNSIGNED NOT NULL COMMENT '订单ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `amount` DECIMAL(10,2) NOT NULL COMMENT '佣金金额',
  `reason` VARCHAR(100) NOT NULL COMMENT '追偿原因',
  `operator_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '操作管理员ID',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_commission_id` (`commission_id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='佣金追偿日志表';

-- 5. 用户表添加邀请码字段（如需要）
-- ALTER TABLE `users` ADD COLUMN `invite_code` VARCHAR(20) DEFAULT NULL COMMENT '用户邀请码' AFTER `status`;
-- CREATE UNIQUE INDEX `uk_invite_code` ON `users` (`invite_code`);
