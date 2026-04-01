-- ============================================
-- 智慧旅游综合服务平台 - 商户入驻表
-- 日期: 2026-03-29
-- Issue 2 Fix: 商户注册接口所需表结构
-- ============================================

-- 1. 商户主表
CREATE TABLE IF NOT EXISTS `merchants` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '商户ID',
  `name` VARCHAR(200) NOT NULL COMMENT '商户名称',
  `type` VARCHAR(20) NOT NULL COMMENT '商户类型: platform_admin/scenic_spot/hotel/restaurant',
  `logo` VARCHAR(500) DEFAULT NULL COMMENT '商户Logo',
  `banner` VARCHAR(500) DEFAULT NULL COMMENT '商户Banner图',
  `contact_name` VARCHAR(50) DEFAULT NULL COMMENT '联系人姓名',
  `contact_phone` VARCHAR(20) DEFAULT NULL COMMENT '联系人电话',
  `contact_email` VARCHAR(100) DEFAULT NULL COMMENT '联系人邮箱',
  `province` VARCHAR(50) DEFAULT NULL COMMENT '所在省份',
  `city` VARCHAR(50) DEFAULT NULL COMMENT '所在城市',
  `district` VARCHAR(50) DEFAULT NULL COMMENT '所在区县',
  `address` VARCHAR(500) DEFAULT NULL COMMENT '详细地址',
  `longitude` DECIMAL(10, 6) DEFAULT NULL COMMENT '经度',
  `latitude` DECIMAL(10, 6) DEFAULT NULL COMMENT '纬度',
  `license_no` VARCHAR(50) DEFAULT NULL COMMENT '营业执照号',
  `license_img` VARCHAR(500) DEFAULT NULL COMMENT '营业执照图片',
  `bank_name` VARCHAR(100) DEFAULT NULL COMMENT '开户银行',
  `bank_branch` VARCHAR(200) DEFAULT NULL COMMENT '支行名称',
  `bank_account` VARCHAR(50) DEFAULT NULL COMMENT '银行账号',
  `bank_username` VARCHAR(100) DEFAULT NULL COMMENT '开户名',
  `settlement_type` TINYINT DEFAULT 1 COMMENT '结算方式: 1自动结算 2手动提现',
  `settlement_rate` DECIMAL(4, 4) DEFAULT 0.0025 COMMENT '平台抽成比例',
  `min_withdraw` DECIMAL(10, 2) DEFAULT 100.00 COMMENT '最低提现额度',
  `balance` DECIMAL(12, 2) DEFAULT 0.00 COMMENT '账户余额',
  `total_income` DECIMAL(12, 2) DEFAULT 0.00 COMMENT '累计收入',
  `total_withdraw` DECIMAL(12, 2) DEFAULT 0.00 COMMENT '累计提现',
  `status` TINYINT DEFAULT 0 COMMENT '状态: 0待审核 1正常 2禁用 3拒绝',
  `reject_reason` VARCHAR(500) DEFAULT NULL COMMENT '拒绝原因',
  `login_count` INT DEFAULT 0 COMMENT '登录次数',
  `last_login_time` DATETIME DEFAULT NULL COMMENT '最后登录时间',
  `last_login_ip` VARCHAR(45) DEFAULT NULL COMMENT '最后登录IP',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商户表';

-- 2. 商户操作日志表
CREATE TABLE IF NOT EXISTS `merchant_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `merchant_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '商户ID',
  `operator_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '操作员ID',
  `operator_name` VARCHAR(50) DEFAULT NULL COMMENT '操作员姓名',
  `action` VARCHAR(50) NOT NULL COMMENT '操作类型: register/login/update/status_change',
  `content` VARCHAR(1000) DEFAULT NULL COMMENT '操作内容',
  `ip` VARCHAR(45) DEFAULT NULL COMMENT 'IP地址',
  `user_agent` VARCHAR(500) DEFAULT NULL COMMENT '浏览器信息',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`id`),
  KEY `idx_merchant_id` (`merchant_id`),
  KEY `idx_action` (`action`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商户操作日志表';

-- 3. 退款申请表
CREATE TABLE IF NOT EXISTS `refund_requests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '退款ID',
  `order_id` BIGINT UNSIGNED NOT NULL COMMENT '订单ID',
  `user_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '申请人ID',
  `amount` DECIMAL(10, 2) NOT NULL COMMENT '退款金额',
  `reason` VARCHAR(500) DEFAULT NULL COMMENT '退款原因',
  `status` VARCHAR(20) DEFAULT 'pending' COMMENT '状态: pending/success/rejected',
  `admin_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '处理管理员ID',
  `admin_remark` VARCHAR(500) DEFAULT NULL COMMENT '处理备注',
  `process_time` DATETIME DEFAULT NULL COMMENT '处理时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退款申请表';

-- 4. 提现申请表
CREATE TABLE IF NOT EXISTS `withdraw_requests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '提现ID',
  `merchant_id` BIGINT UNSIGNED NOT NULL COMMENT '商户ID',
  `amount` DECIMAL(10, 2) NOT NULL COMMENT '提现金额',
  `fee` DECIMAL(10, 2) DEFAULT 0.00 COMMENT '手续费',
  `actual_amount` DECIMAL(10, 2) NOT NULL COMMENT '实际到账金额',
  `bank_name` VARCHAR(100) DEFAULT NULL COMMENT '开户银行',
  `bank_account` VARCHAR(50) DEFAULT NULL COMMENT '银行账号',
  `bank_username` VARCHAR(100) DEFAULT NULL COMMENT '开户名',
  `status` TINYINT DEFAULT 0 COMMENT '状态: 0待审核 1已打款 2已拒绝 3已取消',
  `remark` VARCHAR(500) DEFAULT NULL COMMENT '审核备注',
  `admin_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '处理管理员ID',
  `process_time` DATETIME DEFAULT NULL COMMENT '处理时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
  PRIMARY KEY (`id`),
  KEY `idx_merchant_id` (`merchant_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='提现申请表';

-- 5. 结算记录表
CREATE TABLE IF NOT EXISTS `settlement_records` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '结算ID',
  `order_id` BIGINT UNSIGNED NOT NULL COMMENT '订单ID',
  `merchant_id` BIGINT UNSIGNED NOT NULL COMMENT '商户ID',
  `order_amount` DECIMAL(10, 2) NOT NULL COMMENT '订单金额',
  `platform_fee` DECIMAL(10, 2) DEFAULT 0.00 COMMENT '平台抽成',
  `merchant_amount` DECIMAL(10, 2) NOT NULL COMMENT '商户应得',
  `status` TINYINT DEFAULT 0 COMMENT '状态: 0待结算 1已结算 2已提现',
  `settle_time` DATETIME DEFAULT NULL COMMENT '结算时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_merchant_id` (`merchant_id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='结算记录表';

-- 6. 核销日志表（确保存在）
CREATE TABLE IF NOT EXISTS `verify_logs` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `order_id` BIGINT DEFAULT NULL,
  `order_no` VARCHAR(32) DEFAULT NULL,
  `verify_code` VARCHAR(20) DEFAULT NULL,
  `operator_id` BIGINT DEFAULT NULL COMMENT '操作员ID',
  `operator_name` VARCHAR(100) DEFAULT NULL COMMENT '操作员姓名',
  `verify_way` VARCHAR(20) DEFAULT NULL COMMENT '核销方式: manual/scanner',
  `result` VARCHAR(50) DEFAULT NULL COMMENT '结果: success/fail',
  `remark` VARCHAR(200) DEFAULT NULL COMMENT '备注',
  `fail_reason` VARCHAR(200) DEFAULT NULL COMMENT '失败原因',
  `verify_time` DATETIME DEFAULT NULL COMMENT '核销时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_order_id` (`order_id`),
  INDEX `idx_verify_code` (`verify_code`),
  INDEX `idx_operator_id` (`operator_id`),
  INDEX `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='核销日志表';

-- 7. 为现有表添加商户ID字段（如需要）
-- ALTER TABLE `orders` ADD COLUMN `merchant_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '商户ID' AFTER `user_id`;
-- ALTER TABLE `orders` ADD INDEX `idx_merchant_id` (`merchant_id`);
