CREATE TABLE IF NOT EXISTS knowledge_base (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL COMMENT '标题',
  category VARCHAR(50) DEFAULT 'general' COMMENT '分类',
  content TEXT COMMENT '富文本内容',
  cover VARCHAR(500) DEFAULT '' COMMENT '封面图',
  tags JSON DEFAULT NULL COMMENT '标签',
  views INT DEFAULT 0 COMMENT '浏览次数',
  sort INT DEFAULT 0 COMMENT '排序',
  status TINYINT DEFAULT 1 COMMENT '状态 1启用 0禁用',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_category (category),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='景点知识库表';

CREATE TABLE IF NOT EXISTS faq (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  question VARCHAR(500) NOT NULL COMMENT '问题',
  answer TEXT COMMENT '回答',
  category VARCHAR(50) DEFAULT 'general' COMMENT '分类',
  sort INT DEFAULT 0 COMMENT '排序',
  views INT DEFAULT 0 COMMENT '浏览次数',
  status TINYINT DEFAULT 1 COMMENT '状态 1启用 0禁用',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_category (category),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='常见问题FAQ表';

CREATE TABLE IF NOT EXISTS user_guides (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL COMMENT '标题',
  subtitle VARCHAR(300) DEFAULT '' COMMENT '副标题',
  content TEXT COMMENT '富文本内容',
  cover VARCHAR(500) DEFAULT '' COMMENT '封面图',
  category VARCHAR(50) DEFAULT 'guide' COMMENT '分类',
  icon VARCHAR(100) DEFAULT '' COMMENT '图标',
  sort INT DEFAULT 0 COMMENT '排序',
  status TINYINT DEFAULT 1 COMMENT '状态',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_category (category),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户指南表';

CREATE TABLE IF NOT EXISTS guide_routes (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(200) NOT NULL COMMENT '路线名称',
  description TEXT COMMENT '路线描述',
  cover VARCHAR(500) DEFAULT '' COMMENT '封面图',
  distance DECIMAL(10,2) DEFAULT 0 COMMENT '总距离km',
  duration INT DEFAULT 0 COMMENT '预计时长分钟',
  difficulty VARCHAR(20) DEFAULT 'easy' COMMENT '难度 easy/normal/hard',
  suitable_for VARCHAR(200) DEFAULT '' COMMENT '适合人群',
  spots JSON DEFAULT NULL COMMENT '途经景点',
  cover_images JSON DEFAULT NULL COMMENT '路线图片集',
  tips TEXT COMMENT '游览提示',
  sort INT DEFAULT 0 COMMENT '排序',
  status TINYINT DEFAULT 1 COMMENT '状态',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='导览路线表';

CREATE TABLE IF NOT EXISTS audio_guides (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  spot_id BIGINT DEFAULT NULL COMMENT '关联景点ID',
  spot_name VARCHAR(200) DEFAULT '' COMMENT '景点名称',
  title VARCHAR(200) NOT NULL COMMENT '语音标题',
  description TEXT COMMENT '语音描述',
  audio_url VARCHAR(500) NOT NULL COMMENT '音频URL',
  duration INT DEFAULT 0 COMMENT '时长秒',
  script TEXT COMMENT '语音文案',
  cover VARCHAR(500) DEFAULT '' COMMENT '封面图',
  sort INT DEFAULT 0 COMMENT '排序',
  status TINYINT DEFAULT 1 COMMENT '状态',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_spot_id (spot_id),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='语音导览表';

CREATE TABLE IF NOT EXISTS location_cache (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  type VARCHAR(20) NOT NULL COMMENT '类型 attraction/hotel/restaurant',
  item_id BIGINT NOT NULL COMMENT '关联项目ID',
  name VARCHAR(200) DEFAULT '' COMMENT '名称',
  latitude DECIMAL(10,8) NOT NULL COMMENT '纬度',
  longitude DECIMAL(11,8) NOT NULL COMMENT '经度',
  address VARCHAR(500) DEFAULT '' COMMENT '地址',
  floor VARCHAR(50) DEFAULT '' COMMENT '楼层',
  building VARCHAR(100) DEFAULT '' COMMENT '建筑名称',
  indoor TINYINT DEFAULT 0 COMMENT '是否室内定位',
  poi_type VARCHAR(50) DEFAULT '' COMMENT 'POI类型',
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_type_item (type, item_id),
  INDEX idx_indoor (indoor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='位置服务缓存表';

CREATE TABLE IF NOT EXISTS user_locations (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL COMMENT '用户ID',
  latitude DECIMAL(10,8) NOT NULL COMMENT '纬度',
  longitude DECIMAL(11,8) NOT NULL COMMENT '经度',
  accuracy DECIMAL(10,2) DEFAULT 0 COMMENT '精度m',
  floor VARCHAR(50) DEFAULT '' COMMENT '楼层',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user_id (user_id),
  INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户位置记录表';

CREATE TABLE IF NOT EXISTS recommend_logs (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL COMMENT '用户ID',
  type VARCHAR(20) NOT NULL COMMENT '推荐类型',
  item_id BIGINT NOT NULL COMMENT '推荐项目ID',
  score DECIMAL(5,3) DEFAULT 0 COMMENT '推荐得分',
  reason VARCHAR(100) DEFAULT '' COMMENT '推荐原因',
  position INT DEFAULT 0 COMMENT '推荐位次',
  clicked TINYINT DEFAULT 0 COMMENT '是否点击',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user_id (user_id),
  INDEX idx_type (type),
  INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='推荐记录表';

CREATE TABLE IF NOT EXISTS user_preferences (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL COMMENT '用户ID',
  pref_type VARCHAR(20) NOT NULL COMMENT '偏好类型',
  pref_value VARCHAR(100) NOT NULL COMMENT '偏好值',
  weight DECIMAL(3,2) DEFAULT 1.00 COMMENT '权重',
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_user_pref (user_id, pref_type, pref_value),
  INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户偏好表';

CREATE TABLE IF NOT EXISTS notices (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL COMMENT '通知标题',
  content TEXT COMMENT '通知内容',
  type VARCHAR(30) DEFAULT 'system' COMMENT '类型',
  cover VARCHAR(500) DEFAULT '' COMMENT '封面图',
  link_type VARCHAR(20) DEFAULT '' COMMENT '跳转类型',
  link_value VARCHAR(200) DEFAULT '' COMMENT '跳转值',
  target VARCHAR(20) DEFAULT 'all' COMMENT '推送目标',
  target_ids JSON DEFAULT NULL COMMENT '指定用户ID列表',
  status TINYINT DEFAULT 1 COMMENT '状态',
  publish_time DATETIME DEFAULT NULL COMMENT '发布时间',
  end_time DATETIME DEFAULT NULL COMMENT '结束时间',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_status (status),
  INDEX idx_publish_time (publish_time),
  INDEX idx_target (target)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统通知表';

CREATE TABLE IF NOT EXISTS messages (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL COMMENT '用户ID',
  type VARCHAR(30) NOT NULL COMMENT '消息类型',
  title VARCHAR(200) NOT NULL COMMENT '消息标题',
  content TEXT COMMENT '消息内容',
  data JSON DEFAULT NULL COMMENT '扩展数据',
  is_read TINYINT DEFAULT 0 COMMENT '是否已读',
  read_time DATETIME DEFAULT NULL COMMENT '阅读时间',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user_id (user_id),
  INDEX idx_is_read (is_read),
  INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户消息表';
