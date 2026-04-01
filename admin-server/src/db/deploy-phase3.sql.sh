#!/bin/bash
# Phase 3 部署脚本 - 在服务器上执行
# 用法: bash deploy-phase3.sql.sh

SSH_HOST="49.234.51.136"
SSH_USER="root"
DB_HOST="localhost"
DB_USER="root"
DB_PASS="${DB_PASSWORD:-}"
DB_NAME="tourist_db"

echo "=== Phase 3 数据库部署 ==="
echo "目标服务器: $SSH_HOST"

# 创建临时SQL文件内容
SQL_CONTENT=$(cat <<'EOF'
USE `tourist_db`;

-- 知识库表
CREATE TABLE IF NOT EXISTS `knowledge_base` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `title` VARCHAR(200) NOT NULL COMMENT '标题',
  `category` VARCHAR(50) DEFAULT 'general' COMMENT '分类 general/history/culture/guide/tips',
  `content` TEXT COMMENT '富文本内容',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `tags` JSON DEFAULT NULL COMMENT '标签',
  `views` INT DEFAULT 0 COMMENT '浏览次数',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1 COMMENT '状态 1启用 0禁用',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_category` (`category`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='景点知识库表';

-- FAQ表
CREATE TABLE IF NOT EXISTS `faq` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `question` VARCHAR(500) NOT NULL COMMENT '问题',
  `answer` TEXT COMMENT '回答',
  `category` VARCHAR(50) DEFAULT 'general' COMMENT '分类 general/ticket/hotel/restaurant/order/refund',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `views` INT DEFAULT 0 COMMENT '浏览次数',
  `status` TINYINT DEFAULT 1 COMMENT '状态 1启用 0禁用',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_category` (`category`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='常见问题FAQ表';

-- 用户指南表
CREATE TABLE IF NOT EXISTS `user_guides` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `title` VARCHAR(200) NOT NULL COMMENT '标题',
  `subtitle` VARCHAR(300) DEFAULT '' COMMENT '副标题',
  `content` TEXT COMMENT '富文本内容',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `category` VARCHAR(50) DEFAULT 'guide' COMMENT '分类 guide/faq/tips/policy',
  `icon` VARCHAR(100) DEFAULT '' COMMENT '图标',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_category` (`category`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户指南表';

-- 导览路线表
CREATE TABLE IF NOT EXISTS `guide_routes` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '路线名称',
  `description` TEXT COMMENT '路线描述',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `distance` DECIMAL(10,2) DEFAULT 0 COMMENT '总距离(km)',
  `duration` INT DEFAULT 0 COMMENT '预计时长(分钟)',
  `difficulty` VARCHAR(20) DEFAULT 'easy' COMMENT '难度 easy/normal/hard',
  `suitable_for` VARCHAR(200) DEFAULT '' COMMENT '适合人群',
  `spots` JSON DEFAULT NULL COMMENT '途经景点',
  `cover_images` JSON DEFAULT NULL COMMENT '路线图片集',
  `tips` TEXT COMMENT '游览提示',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='导览路线表';

-- 语音导览表
CREATE TABLE IF NOT EXISTS `audio_guides` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `spot_id` BIGINT DEFAULT NULL COMMENT '关联景点ID',
  `spot_name` VARCHAR(200) DEFAULT '' COMMENT '景点名称',
  `title` VARCHAR(200) NOT NULL COMMENT '语音标题',
  `description` TEXT COMMENT '语音描述',
  `audio_url` VARCHAR(500) NOT NULL COMMENT '音频URL',
  `duration` INT DEFAULT 0 COMMENT '时长(秒)',
  `script` TEXT COMMENT '语音文案',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `sort` INT DEFAULT 0 COMMENT '排序',
  `status` TINYINT DEFAULT 1 COMMENT '状态',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_spot_id` (`spot_id`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='语音导览表';

-- 位置服务缓存表
CREATE TABLE IF NOT EXISTS `location_cache` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `type` VARCHAR(20) NOT NULL COMMENT '类型 attraction/hotel/restaurant',
  `item_id` BIGINT NOT NULL COMMENT '关联项目ID',
  `name` VARCHAR(200) DEFAULT '' COMMENT '名称',
  `latitude` DECIMAL(10,8) NOT NULL COMMENT '纬度',
  `longitude` DECIMAL(11,8) NOT NULL COMMENT '经度',
  `address` VARCHAR(500) DEFAULT '' COMMENT '地址',
  `floor` VARCHAR(50) DEFAULT '' COMMENT '楼层',
  `building` VARCHAR(100) DEFAULT '' COMMENT '建筑名称',
  `indoor` TINYINT DEFAULT 0 COMMENT '是否室内定位',
  `poi_type` VARCHAR(50) DEFAULT '' COMMENT 'POI类型',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uk_type_item` (`type`, `item_id`),
  INDEX `idx_indoor` (`indoor`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='位置服务缓存表';

-- 用户位置记录表
CREATE TABLE IF NOT EXISTS `user_locations` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `latitude` DECIMAL(10,8) NOT NULL COMMENT '纬度',
  `longitude` DECIMAL(11,8) NOT NULL COMMENT '经度',
  `accuracy` DECIMAL(10,2) DEFAULT 0 COMMENT '精度(m)',
  `floor` VARCHAR(50) DEFAULT '' COMMENT '楼层',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户位置记录表';

-- 推荐记录表
CREATE TABLE IF NOT EXISTS `recommend_logs` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `type` VARCHAR(20) NOT NULL COMMENT '推荐类型 attraction/hotel/restaurant',
  `item_id` BIGINT NOT NULL COMMENT '推荐项目ID',
  `score` DECIMAL(5,3) DEFAULT 0 COMMENT '推荐得分',
  `reason` VARCHAR(100) DEFAULT '' COMMENT '推荐原因',
  `position` INT DEFAULT 0 COMMENT '推荐位次',
  `clicked` TINYINT DEFAULT 0 COMMENT '是否点击',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_type` (`type`),
  INDEX `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='推荐记录表';

-- 用户偏好表
CREATE TABLE IF NOT EXISTS `user_preferences` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `pref_type` VARCHAR(20) NOT NULL COMMENT '偏好类型',
  `pref_value` VARCHAR(100) NOT NULL COMMENT '偏好值',
  `weight` DECIMAL(3,2) DEFAULT 1.00 COMMENT '权重',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uk_user_pref` (`user_id`, `pref_type`, `pref_value`),
  INDEX `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户偏好表';

-- 系统通知表
CREATE TABLE IF NOT EXISTS `notices` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `title` VARCHAR(200) NOT NULL COMMENT '通知标题',
  `content` TEXT COMMENT '通知内容',
  `type` VARCHAR(30) DEFAULT 'system' COMMENT '类型 system/activity/update/maintenance',
  `cover` VARCHAR(500) DEFAULT '' COMMENT '封面图',
  `link_type` VARCHAR(20) DEFAULT '' COMMENT '跳转类型',
  `link_value` VARCHAR(200) DEFAULT '' COMMENT '跳转值',
  `target` VARCHAR(20) DEFAULT 'all' COMMENT '推送目标 all/user/business',
  `target_ids` JSON DEFAULT NULL COMMENT '指定用户ID列表',
  `status` TINYINT DEFAULT 1 COMMENT '状态 1已发布 0草稿',
  `publish_time` DATETIME DEFAULT NULL COMMENT '发布时间',
  `end_time` DATETIME DEFAULT NULL COMMENT '结束时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_status` (`status`),
  INDEX `idx_publish_time` (`publish_time`),
  INDEX `idx_target` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统通知表';

-- 用户消息表
CREATE TABLE IF NOT EXISTS `messages` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `type` VARCHAR(30) NOT NULL COMMENT '消息类型 system/order/coupon/activity/review',
  `title` VARCHAR(200) NOT NULL COMMENT '消息标题',
  `content` TEXT COMMENT '消息内容',
  `data` JSON DEFAULT NULL COMMENT '扩展数据',
  `is_read` TINYINT DEFAULT 0 COMMENT '是否已读',
  `read_time` DATETIME DEFAULT NULL COMMENT '阅读时间',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_is_read` (`is_read`),
  INDEX `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户消息表';

-- 初始化知识库数据
INSERT IGNORE INTO `knowledge_base` (`title`, `category`, `content`, `tags`, `sort`, `status`) VALUES
('景区游览指南', 'guide', '<p>欢迎来到智慧旅游景区！本指南将帮助您更好地规划游览行程。</p><p>建议游览时间：2-4小时</p>', '["游览","入门"]', 1, 1),
('历史文化介绍', 'history', '<p>本景区历史悠久，可追溯至唐朝年间。</p>', '["历史","文化"]', 2, 1),
('特色美食推荐', 'tips', '<p>景区周边有多家特色餐厅，推荐尝试当地特色美食。</p>', '["美食","推荐"]', 3, 1);

INSERT IGNORE INTO `faq` (`question`, `answer`, `category`, `sort`, `status`) VALUES
('开放时间是什么时候？', '景区开放时间为每日8:00-18:00，17:30停止入园。', 'general', 1, 1),
('门票价格是多少？', '门票价格根据季节和票种有所不同，请查看具体景点详情。', 'ticket', 2, 1),
('可以退票吗？', '未使用的门票可在游玩日前一天申请退票，收取10%手续费。', 'refund', 3, 1),
('有停车场吗？', '景区设有大型停车场，小型车停车费20元/次。', 'general', 4, 1),
('可以带宠物吗？', '除导盲犬外，其他宠物禁止入园。', 'general', 5, 1);

INSERT IGNORE INTO `user_guides` (`title`, `subtitle`, `content`, `category`, `icon`, `sort`, `status`) VALUES
('新手入门', '第一次来？先看看这个', '<p>欢迎来到我们的智慧旅游平台！</p>', 'guide', 'compass', 1, 1),
('门票预订指南', '如何预订门票', '<p>预订门票非常简单。</p>', 'guide', 'ticket', 2, 1),
('退款政策', '了解退款规则', '<p>游玩日前一天可申请退款。</p>', 'policy', 'info', 3, 1);

INSERT IGNORE INTO `guide_routes` (`name`, `description`, `distance`, `duration`, `difficulty`, `suitable_for`, `spots`, `tips`, `sort`, `status`) VALUES
('经典全景路线', '涵盖景区主要景点的经典路线', 3.5, 180, 'easy', '所有游客', '[{"spot_id":1,"order":1,"name":"入口广场","latitude":30.5728,"longitude":114.2725}]', '建议早上9点入园。', 1, 1);

INSERT IGNORE INTO `audio_guides` (`spot_id`, `spot_name`, `title`, `audio_url`, `duration`, `script`, `sort`, `status`) VALUES
(1, '入口广场', '入口广场语音介绍', '/uploads/audio/entrance.mp3', 120, '欢迎来到景区入口广场...', 1, 1);

INSERT IGNORE INTO `notices` (`title`, `content`, `type`, `status`, `publish_time`) VALUES
('欢迎使用智慧旅游平台', '欢迎来到我们的智慧旅游服务平台，祝您旅途愉快！', 'system', 1, NOW()),
('景区最新活动', '即日起至月底，门票8折优惠，欢迎预订！', 'activity', 1, NOW());
EOF
)

# 尝试本地执行（如果MySQL在本地）
if command -v mysql &> /dev/null; then
    echo "[本地执行] 正在导入SQL..."
    if [ -n "$DB_PASS" ]; then
        echo "$SQL_CONTENT" | mysql -u "$DB_USER" -p"$DB_PASS" 2>&1
    else
        echo "$SQL_CONTENT" | mysql -u "$DB_USER" 2>&1
    fi
    echo "完成!"
else
    echo "[远程部署] 请在服务器上执行以下命令:"
    echo "----------------------------------------------------------------"
    echo "$SQL_CONTENT"
    echo "----------------------------------------------------------------"
    echo "或者使用: mysql -u root -p tourist_db < phase3-schemas.sql"
fi
