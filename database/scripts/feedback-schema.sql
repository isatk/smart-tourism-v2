-- =============================================
-- 用户反馈闭环管理体系 - 数据库表结构
-- 项目：智慧旅游综合服务平台
-- 版本：V1.0
-- 日期：2026-04-02
-- =============================================

USE weiqing;

-- -------------------------------------------
-- 1. 用户反馈主表
-- -------------------------------------------
DROP TABLE IF EXISTS `feedback`;
CREATE TABLE `feedback` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '反馈ID',
  `feedback_no` VARCHAR(32) NOT NULL COMMENT '反馈编号，格式FB+日期+6位序号',
  `content` TEXT NOT NULL COMMENT '反馈内容原文',
  `content_hash` VARCHAR(64) DEFAULT NULL COMMENT '内容MD5(去重用)',
  `channel` VARCHAR(20) NOT NULL DEFAULT 'miniprogram' COMMENT '渠道来源: miniprogram/rating/survey/appstore/social',
  `category` ENUM('bug','feature','complaint','consult','suggestion') DEFAULT NULL COMMENT '分类',
  `category_confidence` DECIMAL(5,4) DEFAULT NULL COMMENT '分类置信度 0.0000-1.0000',
  `priority` ENUM('P0','P1','P2','P3') DEFAULT NULL COMMENT '优先级',
  `status` ENUM('pending','processing','need_more_info','resolved','closed','reopened') DEFAULT 'pending' COMMENT '状态',
  `user_id` INT UNSIGNED DEFAULT NULL COMMENT '用户ID',
  `user_nickname` VARCHAR(64) DEFAULT NULL COMMENT '用户昵称',
  `user_phone` VARCHAR(20) DEFAULT NULL COMMENT '用户手机号',
  `order_id` INT UNSIGNED DEFAULT NULL COMMENT '关联订单ID',
  `order_no` VARCHAR(32) DEFAULT NULL COMMENT '关联订单编号',
  `product_id` INT UNSIGNED DEFAULT NULL COMMENT '关联产品ID',
  `product_name` VARCHAR(128) DEFAULT NULL COMMENT '关联产品名称',
  `handler_id` INT UNSIGNED DEFAULT NULL COMMENT '处理人ID',
  `handler_name` VARCHAR(64) DEFAULT NULL COMMENT '处理人姓名',
  `handler_role` VARCHAR(32) DEFAULT NULL COMMENT '处理人角色',
  `processing_start_at` DATETIME DEFAULT NULL COMMENT '开始处理时间',
  `resolved_at` DATETIME DEFAULT NULL COMMENT '解决时间',
  `closed_at` DATETIME DEFAULT NULL COMMENT '关闭时间',
  `response_time_minutes` INT UNSIGNED DEFAULT NULL COMMENT '响应耗时(分钟)',
  `resolution_time_minutes` INT UNSIGNED DEFAULT NULL COMMENT '处理耗时(分钟)',
  `auto_reply_sent` TINYINT(1) DEFAULT 0 COMMENT '是否已发送自动回复',
  `auto_reply_id` INT UNSIGNED DEFAULT NULL COMMENT '自动回复记录ID',
  `escalation_count` INT UNSIGNED DEFAULT 0 COMMENT '升级次数',
  `escalation_history` JSON DEFAULT NULL COMMENT '升级历史记录',
  `reopen_count` INT UNSIGNED DEFAULT 0 COMMENT '重新打开次数',
  `reopen_reason` TEXT DEFAULT NULL COMMENT '重新打开原因',
  `satisfaction_score` TINYINT UNSIGNED DEFAULT NULL COMMENT '满意度评分(1-5)',
  `nps_score` TINYINT UNSIGNED DEFAULT NULL COMMENT 'NPS评分(0-10)',
  `internal_remark` TEXT DEFAULT NULL COMMENT '内部备注',
  `resolution_summary` TEXT DEFAULT NULL COMMENT '处理结果摘要',
  `source_data` JSON DEFAULT NULL COMMENT '原始渠道数据',
  `classifier_version` VARCHAR(20) DEFAULT 'v1' COMMENT '分类器版本',
  `classified_by` ENUM('auto','manual') DEFAULT 'auto' COMMENT '分类来源',
  `ip_address` VARCHAR(45) DEFAULT NULL COMMENT '用户IP地址',
  `user_agent` VARCHAR(256) DEFAULT NULL COMMENT '用户UA',
  `ext_info` JSON DEFAULT NULL COMMENT '扩展信息',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_feedback_no` (`feedback_no`),
  KEY `idx_category` (`category`),
  KEY `idx_priority` (`priority`),
  KEY `idx_status` (`status`),
  KEY `idx_channel` (`channel`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_handler_id` (`handler_id`),
  KEY `idx_content_hash` (`content_hash`),
  KEY `idx_category_status` (`category`,`status`),
  KEY `idx_priority_status` (`priority`,`status`),
  KEY `idx_satisfaction_score` (`satisfaction_score`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户反馈表';

-- -------------------------------------------
-- 2. 反馈回复记录表
-- -------------------------------------------
DROP TABLE IF EXISTS `feedback_reply`;
CREATE TABLE `feedback_reply` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '回复ID',
  `feedback_id` INT UNSIGNED NOT NULL COMMENT '反馈ID',
  `reply_no` VARCHAR(32) NOT NULL COMMENT '回复编号',
  `reply_type` ENUM('auto','manual','system') NOT NULL DEFAULT 'auto' COMMENT '回复类型',
  `direction` ENUM('outbound','inbound') NOT NULL DEFAULT 'outbound' COMMENT '方向: outbound=回复用户, inbound=用户消息',
  `content` TEXT NOT NULL COMMENT '回复内容',
  `template_id` VARCHAR(64) DEFAULT NULL COMMENT '使用的模板ID',
  `matched_keywords` JSON DEFAULT NULL COMMENT '匹配的关键词',
  `sender_id` INT UNSIGNED DEFAULT NULL COMMENT '发送人ID(system/handler)',
  `sender_name` VARCHAR(64) DEFAULT NULL COMMENT '发送人姓名',
  `is_read` TINYINT(1) DEFAULT 0 COMMENT '是否已读',
  `read_at` DATETIME DEFAULT NULL COMMENT '阅读时间',
  `user_feedback` VARCHAR(32) DEFAULT NULL COMMENT '用户后续反馈: null/satisfied/unsatisfied/question/reopen',
  `channel` VARCHAR(20) DEFAULT 'miniprogram' COMMENT '渠道',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_reply_no` (`reply_no`),
  KEY `idx_feedback_id` (`feedback_id`),
  KEY `idx_reply_type` (`reply_type`),
  KEY `idx_direction` (`direction`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='反馈回复记录表';

-- -------------------------------------------
-- 3. 反馈分类关键词表
-- -------------------------------------------
DROP TABLE IF EXISTS `feedback_category`;
CREATE TABLE `feedback_category` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `category` ENUM('bug','feature','complaint','consult','suggestion') NOT NULL COMMENT '分类',
  `priority` ENUM('P0','P1','P2','P3') DEFAULT NULL COMMENT '关联优先级',
  `keyword` VARCHAR(100) NOT NULL COMMENT '关键词',
  `keyword_type` ENUM('include','exact','regex') DEFAULT 'include' COMMENT '匹配类型',
  `weight` DECIMAL(5,2) DEFAULT 1.00 COMMENT '关键词权重',
  `position_weight` TINYINT(1) DEFAULT 1 COMMENT '是否考虑位置权重',
  `is_active` TINYINT(1) DEFAULT 1 COMMENT '是否启用',
  `is_p0_keyword` TINYINT(1) DEFAULT 0 COMMENT '是否P0阻断关键词',
  `is_p1_keyword` TINYINT(1) DEFAULT 0 COMMENT '是否P1严重关键词',
  `description` VARCHAR(255) DEFAULT NULL COMMENT '说明',
  `created_by` INT UNSIGNED DEFAULT NULL,
  `updated_by` INT UNSIGNED DEFAULT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_keyword_category` (`keyword`,`category`),
  KEY `idx_category` (`category`),
  KEY `idx_priority` (`priority`),
  KEY `idx_is_active` (`is_active`),
  KEY `idx_is_p0` (`is_p0_keyword`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='反馈分类关键词表';

-- -------------------------------------------
-- 4. 满意度评价表
-- -------------------------------------------
DROP TABLE IF EXISTS `feedback_satisfaction`;
CREATE TABLE `feedback_satisfaction` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '评价ID',
  `feedback_id` INT UNSIGNED NOT NULL COMMENT '反馈ID',
  `user_id` INT UNSIGNED DEFAULT NULL COMMENT '用户ID',
  `overall_score` TINYINT UNSIGNED NOT NULL COMMENT '总体满意度(1-5)',
  `response_speed_score` TINYINT UNSIGNED DEFAULT NULL COMMENT '响应速度评分(1-5)',
  `solution_quality_score` TINYINT UNSIGNED DEFAULT NULL COMMENT '解决方案质量(1-5)',
  `service_attitude_score` TINYINT UNSIGNED DEFAULT NULL COMMENT '服务态度评分(1-5)',
  `nps_score` TINYINT UNSIGNED DEFAULT NULL COMMENT 'NPS评分(0-10)',
  `comment` TEXT DEFAULT NULL COMMENT '用户评价文字',
  `is_recommended` TINYINT(1) DEFAULT NULL COMMENT '是否推荐',
  `low_score_reason` VARCHAR(255) DEFAULT NULL COMMENT '低分原因',
  `improve_suggestion` TEXT DEFAULT NULL COMMENT '改进建议',
  `satisfaction_status` ENUM('pending','invited','submitted','reminded','expired') DEFAULT 'pending' COMMENT '状态',
  `invite_sent_at` DATETIME DEFAULT NULL COMMENT '邀请评价时间',
  `submitted_at` DATETIME DEFAULT NULL COMMENT '提交时间',
  `reminder_count` INT UNSIGNED DEFAULT 0 COMMENT '提醒次数',
  `ext_info` JSON DEFAULT NULL COMMENT '扩展信息',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_feedback_id` (`feedback_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_overall_score` (`overall_score`),
  KEY `idx_nps_score` (`nps_score`),
  KEY `idx_submitted_at` (`submitted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='满意度评价表';

-- -------------------------------------------
-- 5. 自动回复模板表
-- -------------------------------------------
DROP TABLE IF EXISTS `feedback_reply_template`;
CREATE TABLE `feedback_reply_template` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `template_code` VARCHAR(64) NOT NULL COMMENT '模板编码',
  `template_name` VARCHAR(128) NOT NULL COMMENT '模板名称',
  `template_type` ENUM('confirm','faq','status_change','satisfaction','holiday','custom') NOT NULL COMMENT '模板类型',
  `category` ENUM('bug','feature','complaint','consult','suggestion','all') DEFAULT 'all' COMMENT '适用分类',
  `priority` ENUM('P0','P1','P2','P3','all') DEFAULT 'all' COMMENT '适用优先级',
  `channel` VARCHAR(20) DEFAULT 'all' COMMENT '适用渠道',
  `content` TEXT NOT NULL COMMENT '模板内容(支持变量占位符)',
  `variables` JSON DEFAULT NULL COMMENT '支持的变量列表',
  `is_active` TINYINT(1) DEFAULT 1,
  `sort_order` INT UNSIGNED DEFAULT 0,
  `created_by` INT UNSIGNED DEFAULT NULL,
  `updated_by` INT UNSIGNED DEFAULT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_template_code` (`template_code`),
  KEY `idx_template_type` (`template_type`),
  KEY `idx_category` (`category`),
  KEY `idx_priority` (`priority`),
  KEY `idx_is_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='自动回复模板表';

-- -------------------------------------------
-- 6. FAQ规则表
-- -------------------------------------------
DROP TABLE IF EXISTS `feedback_faq_rule`;
CREATE TABLE `feedback_faq_rule` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `rule_code` VARCHAR(64) NOT NULL COMMENT '规则编码',
  `rule_name` VARCHAR(128) NOT NULL COMMENT '规则名称',
  `category` ENUM('bug','feature','complaint','consult','suggestion') NOT NULL,
  `keywords` JSON NOT NULL COMMENT '关键词列表(OR关系)',
  `keywords_mode` ENUM('any','all') DEFAULT 'any' COMMENT '关键词匹配模式',
  `exclude_keywords` JSON DEFAULT NULL COMMENT '排除关键词',
  `reply_content` TEXT NOT NULL COMMENT '回复内容',
  `reply_template_id` INT UNSIGNED DEFAULT NULL COMMENT '关联模板ID',
  `priority` INT UNSIGNED DEFAULT 10 COMMENT '优先级(数字越大越优先)',
  `is_active` TINYINT(1) DEFAULT 1,
  `match_count` INT UNSIGNED DEFAULT 0 COMMENT '累计匹配次数',
  `last_matched_at` DATETIME DEFAULT NULL,
  `created_by` INT UNSIGNED DEFAULT NULL,
  `updated_by` INT UNSIGNED DEFAULT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_rule_code` (`rule_code`),
  KEY `idx_category` (`category`),
  KEY `idx_is_active` (`is_active`),
  KEY `idx_priority` (`priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='FAQ规则表';

-- -------------------------------------------
-- 7. 反馈统计视图
-- -------------------------------------------
CREATE OR REPLACE VIEW `v_feedback_stats_daily` AS
SELECT 
  DATE(created_at) AS stat_date,
  channel,
  category,
  priority,
  status,
  COUNT(*) AS total_count,
  SUM(CASE WHEN auto_reply_sent = 1 THEN 1 ELSE 0 END) AS auto_replied_count,
  SUM(CASE WHEN classified_by = 'auto' THEN 1 ELSE 0 END) AS auto_classified_count,
  SUM(CASE WHEN classified_by = 'manual' THEN 1 ELSE 0 END) AS manual_classified_count,
  AVG(response_time_minutes) AS avg_response_minutes,
  AVG(resolution_time_minutes) AS avg_resolution_minutes,
  SUM(CASE WHEN status IN ('resolved','closed') THEN 1 ELSE 0 END) AS resolved_count,
  AVG(satisfaction_score) AS avg_satisfaction_score,
  SUM(escalation_count) AS total_escalations
FROM feedback
WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY DATE(created_at), channel, category, priority, status;

-- -------------------------------------------
-- 8. 插入初始关键词数据
-- -------------------------------------------
INSERT INTO `feedback_category` (`category`, `priority`, `keyword`, `keyword_type`, `weight`, `is_p0_keyword`, `description`) VALUES
-- P0阻断关键词
('bug', 'P0', '无法下单', 'include', 3.00, 1, 'P0阻断问题'),
('bug', 'P0', '无法支付', 'include', 3.00, 1, 'P0阻断问题'),
('bug', 'P0', '崩溃', 'include', 3.00, 1, 'P0阻断问题'),
('bug', 'P0', '闪退', 'include', 3.00, 1, 'P0阻断问题'),
('bug', 'P0', '数据丢失', 'include', 3.00, 1, 'P0阻断问题'),
('bug', 'P0', '白屏', 'include', 2.50, 1, 'P0阻断问题'),
('bug', 'P0', '死机', 'include', 2.50, 1, 'P0阻断问题'),
('bug', 'P0', '功能不能用', 'include', 2.00, 1, 'P0阻断问题'),

-- P1严重关键词
('bug', 'P1', '很慢', 'include', 1.50, 0, 'P1严重问题'),
('bug', 'P1', '卡顿', 'include', 1.50, 0, 'P1严重问题'),
('bug', 'P1', '经常报错', 'include', 1.50, 0, 'P1严重问题'),
('bug', 'P1', '体验差', 'include', 1.50, 0, 'P1严重问题'),
('bug', 'P1', '一直转圈', 'include', 1.50, 0, 'P1严重问题'),
('bug', 'P1', '加载不出来', 'include', 1.50, 0, 'P1严重问题'),

-- Bug普通关键词
('bug', 'P2', '有点慢', 'include', 1.00, 0, 'P2一般问题'),
('bug', 'P2', '偶尔卡', 'include', 1.00, 0, 'P2一般问题'),
('bug', 'P2', '小问题', 'include', 1.00, 0, 'P2一般问题'),
('bug', 'P2', '不太流畅', 'include', 1.00, 0, 'P2一般问题'),
('bug', 'P2', '出错', 'include', 1.00, 0, 'P2一般问题'),
('bug', 'P2', '不好用', 'include', 1.00, 0, 'P2一般问题'),

-- 投诉关键词
('complaint', 'P1', '差评', 'include', 2.00, 0, '投诉类'),
('complaint', 'P1', '投诉', 'include', 2.00, 0, '投诉类'),
('complaint', 'P1', '不满', 'include', 1.50, 0, '投诉类'),
('complaint', 'P1', '太差', 'include', 1.50, 0, '投诉类'),
('complaint', 'P1', '非常失望', 'include', 1.50, 0, '投诉类'),
('complaint', 'P2', '态度差', 'include', 1.00, 0, '投诉类'),
('complaint', 'P2', '不负责任', 'include', 1.00, 0, '投诉类'),
('complaint', 'P2', '敷衍', 'include', 1.00, 0, '投诉类'),

-- 需求关键词
('feature', 'P3', '希望', 'include', 1.00, 0, '需求类'),
('feature', 'P3', '能不能', 'include', 1.00, 0, '需求类'),
('feature', 'P3', '建议增加', 'include', 1.00, 0, '需求类'),
('feature', 'P3', '希望有', 'include', 1.00, 0, '需求类'),
('feature', 'P3', '想要', 'include', 1.00, 0, '需求类'),
('feature', 'P3', '增加一个', 'include', 1.00, 0, '需求类'),
('feature', 'P3', '新增功能', 'include', 1.00, 0, '需求类'),

-- 咨询关键词
('consult', 'P3', '怎么', 'include', 1.00, 0, '咨询类'),
('consult', 'P3', '如何', 'include', 1.00, 0, '咨询类'),
('consult', 'P3', '请问', 'include', 1.00, 0, '咨询类'),
('consult', 'P3', '在哪里', 'include', 1.00, 0, '咨询类'),
('consult', 'P3', '怎么用', 'include', 1.00, 0, '咨询类'),
('consult', 'P3', '如何使用', 'include', 1.00, 0, '咨询类'),

-- 建议关键词
('suggestion', 'P3', '如果', 'include', 0.80, 0, '建议类'),
('suggestion', 'P3', '可以更好', 'include', 0.80, 0, '建议类'),
('suggestion', 'P3', '期待', 'include', 0.80, 0, '建议类'),
('suggestion', 'P3', '希望改进', 'include', 0.80, 0, '建议类'),
('suggestion', 'P3', '建议优化', 'include', 0.80, 0, '建议类'),
('suggestion', 'P3', '优化一下', 'include', 0.80, 0, '建议类');

-- -------------------------------------------
-- 9. 插入初始FAQ规则
-- -------------------------------------------
INSERT INTO `feedback_faq_rule` (`rule_code`, `rule_name`, `category`, `keywords`, `keywords_mode`, `reply_content`, `priority`, `is_active`) VALUES
('faq_account_001', '新用户注册', 'consult', '["注册", "新用户", "第一次", "加入"]', 'any', '📌 新用户注册指引：\n\n1️⃣ 打开微信，搜索「微景旅游」小程序\n2️⃣ 点击【我的】→【登录/注册】\n3️⃣ 输入手机号，点击【获取验证码】\n4️⃣ 输入6位验证码\n5️⃣ 设置登录密码，完成注册\n\n⚠️ 如收不到验证码，请检查手机号是否正确。', 10, 1),

('faq_order_001', '如何下单', 'consult', '["下单", "预订", "怎么买", "如何预订", "购买流程"]', 'any', '📌 预订流程指引：\n\n1️⃣ 选择产品并点击进入详情页\n2️⃣ 选择日期、人数\n3️⃣ 确认订单信息\n4️⃣ 完成支付\n5️⃣ 支付成功后可在「我的订单」查看', 10, 1),

('faq_refund_001', '退款政策', 'consult', '["退款", "退钱", "退款政策", "取消订单"]', 'any', '📌 退款政策：\n\n【未使用订单】\n🕐 提前24小时取消 → 全额退款\n🕐 提前6-24小时 → 退还80%\n🕐 提前不足6小时 → 不退还\n\n如有特殊情况请联系客服处理。', 9, 1),

('faq_payment_001', '支付失败', 'bug', '["支付失败", "无法支付", "支付不了", "支付报错"]', 'any', '📌 支付问题处理：\n\n【常见原因】\n1️⃣ 网络不稳定 → 切换网络后重试\n2️⃣ 账户余额不足\n3️⃣ 订单已超时 → 重新下单\n\n【解决方法】\n1. 退出小程序，重新进入\n2. 更换支付方式\n\n💡 如仍无法解决，请联系客服协助。', 10, 1),

('faq_ticket_001', '门票使用', 'consult', '["门票", "二维码", "怎么取票", "入园凭证"]', 'any', '📌 门票使用指引：\n\n🎫 景区门口：出示订单二维码，扫描入园\n🏨 酒店前台：出示订单编号或二维码\n\n【注意事项】\n- 请保存好二维码，不要提前展示给他人\n- 部分景区需兑换纸质票', 9, 1),

('faq_service_001', '联系客服', 'consult', '["客服", "人工客服", "联系客服", "客服电话"]', 'any', '📌 联系我们：\n\n☎️ 客服热线：400-XXX-XXXX\n⏰ 服务时间：08:00 - 22:00\n\n💬 在线客服：小程序内右下角「客服」按钮', 10, 1);

-- -------------------------------------------
-- 10. 插入确认回复模板
-- -------------------------------------------
INSERT INTO `feedback_reply_template` (`template_code`, `template_name`, `template_type`, `category`, `priority`, `content`, `variables`, `is_active`) VALUES
('confirm_bug_p0', 'Bug类-P0确认回复', 'confirm', 'bug', 'P0', '您好！您的Bug报告已收到 🐛\n\n反馈编号：{id}\n问题类型：Bug报告\n优先级：{priority}\n预计处理时间：{estimateTime}\n\n我们的技术团队会立即排查，请保持手机畅通！\n\n如需补充信息，请回复此消息。', '["id","priority","estimateTime"]', 1),

('confirm_bug_p1', 'Bug类-P1确认回复', 'confirm', 'bug', 'P1', '您好！您的Bug报告已收到 🐛\n\n反馈编号：{id}\n问题类型：Bug报告\n优先级：{priority}\n预计处理时间：{estimateTime}\n\n我们的技术团队会尽快排查，感谢您的耐心等待！', '["id","priority","estimateTime"]', 1),

('confirm_complaint', '投诉类确认回复', 'confirm', 'complaint', 'all', '您好！您的反馈已收到，我们高度重视 😔\n\n反馈编号：{id}\n问题类型：投诉反馈\n优先级：{priority}\n预计处理时间：{estimateTime}\n\n我们的客服团队会立即跟进！\n\n给您带来不便，我们深表歉意！', '["id","priority","estimateTime"]', 1),

('confirm_consult', '咨询类确认回复', 'confirm', 'consult', 'all', '您好！咨询已收到 📝\n\n反馈编号：{id}\n预计回复时间：30分钟内\n\n如需紧急帮助，请拨打客服热线：400-XXX-XXXX', '["id"]', 1),

('confirm_default', '默认确认回复', 'confirm', 'all', 'all', '您好！您的反馈已收到 ✅\n\n反馈编号：{id}\n我们会在{estimateTime}内处理，感谢您的耐心等待！', '["id","estimateTime"]', 1),

('status_processing', '处理中状态通知', 'status_change', 'all', 'all', '📢 反馈进度更新\n\n反馈编号：{id}\n当前状态：处理中 🛠️\n处理人员：{handler}\n\n我们正在积极处理中，请耐心等待。', '["id","handler"]', 1),

('status_resolved', '已解决状态通知', 'status_change', 'all', 'all', '✅ 问题已解决\n\n反馈编号：{id}\n处理结果：{solution}\n\n如仍有疑问，请回复此消息。\n请对我们的服务评分：{scoreUrl}', '["id","solution","scoreUrl"]', 1),

('status_closed', '已关闭状态通知', 'status_change', 'all', 'all', '📋 反馈已关闭\n\n反馈编号：{id}\n\n感谢您的反馈，祝您生活愉快！🎉', '["id"]', 1);
