-- 用户反馈闭环管理体系 - 数据库脚本
-- 数据库: weiqing
-- 版本: v1.0
-- 创建日期: 2026-04-02

-- ============================================================
-- 1. 需求池表
-- ============================================================
DROP TABLE IF EXISTS requirement_pool;

CREATE TABLE requirement_pool (
  id INT PRIMARY KEY AUTO_INCREMENT,
  
  -- 基本信息
  title VARCHAR(200) NOT NULL COMMENT '需求标题(简洁明确)',
  description TEXT COMMENT '需求详细描述',
  
  -- 分类信息
  source ENUM('user_feedback','internal','competitor','strategy') 
    DEFAULT 'user_feedback' COMMENT '需求来源',
  category VARCHAR(50) COMMENT '功能分类(景点/酒店/订单/支付/用户...)',
  sub_category VARCHAR(50) COMMENT '子分类',
  
  -- 优先级(动态计算)
  priority ENUM('P0','P1','P2','P3') DEFAULT 'P2' COMMENT '优先级',
  priority_score INT DEFAULT 0 COMMENT '优先级分数(自动计算)',
  
  -- 状态流转
  status ENUM('pending','approved','in_progress','testing','done','rejected') 
    DEFAULT 'pending' COMMENT '状态',
  rejection_reason VARCHAR(200) COMMENT '驳回原因',
  
  -- 用户反馈关联
  user_count INT DEFAULT 0 COMMENT '提出该需求的用户数',
  feedback_ids TEXT COMMENT '关联的反馈ID列表(JSON)',
  
  -- 工作量评估
  estimated_hours INT DEFAULT 0 COMMENT '预估工时(小时)',
  actual_hours INT DEFAULT 0 COMMENT '实际工时(小时)',
  
  -- 人员分配
  assignee VARCHAR(50) COMMENT '负责人',
  developer VARCHAR(50) COMMENT '开发人员',
  tester VARCHAR(50) COMMENT '测试人员',
  
  -- 版本规划
  version VARCHAR(20) COMMENT '计划版本号',
  target_date DATE COMMENT '目标完成日期',
  
  -- 效果追踪
  satisfaction_boost DECIMAL(3,2) DEFAULT 0 COMMENT '预计满意度提升',
  actual_boost DECIMAL(3,2) DEFAULT 0 COMMENT '实际满意度提升',
  
  -- 时间戳
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  resolved_at DATETIME COMMENT '解决时间',
  
  -- 索引
  INDEX idx_status (status),
  INDEX idx_priority (priority),
  INDEX idx_source (source),
  INDEX idx_category (category),
  INDEX idx_assignee (assignee),
  INDEX idx_version (version),
  INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='需求池';

-- ============================================================
-- 2. 需求变更记录表
-- ============================================================
DROP TABLE IF EXISTS requirement_history;

CREATE TABLE requirement_history (
  id INT PRIMARY KEY AUTO_INCREMENT,
  requirement_id INT NOT NULL COMMENT '需求ID',
  action ENUM('create','update','status_change','comment') NOT NULL COMMENT '操作类型',
  field_name VARCHAR(50) COMMENT '变更字段',
  old_value TEXT COMMENT '旧值',
  new_value TEXT COMMENT '新值',
  operator VARCHAR(50) COMMENT '操作人',
  note TEXT COMMENT '备注',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_requirement (requirement_id),
  INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='需求变更记录';

-- ============================================================
-- 3. 需求评论表
-- ============================================================
DROP TABLE IF EXISTS requirement_comments;

CREATE TABLE requirement_comments (
  id INT PRIMARY KEY AUTO_INCREMENT,
  requirement_id INT NOT NULL,
  user_id VARCHAR(50) NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_requirement (requirement_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='需求评论';

-- ============================================================
-- 4. 满意度评分表 (如果不存在)
-- ============================================================
DROP TABLE IF EXISTS feedback_satisfaction;

CREATE TABLE feedback_satisfaction (
  id INT PRIMARY KEY AUTO_INCREMENT,
  feedback_id INT COMMENT '关联反馈ID',
  user_id VARCHAR(50) COMMENT '用户ID',
  score TINYINT COMMENT '满意度评分(0-10)',
  feature_module VARCHAR(50) COMMENT '功能模块',
  comment TEXT COMMENT '评价内容',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_feedback (feedback_id),
  INDEX idx_user (user_id),
  INDEX idx_score (score),
  INDEX idx_module (feature_module)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='满意度评分表';

-- ============================================================
-- 5. 反馈表扩展字段 (如果feedback表已存在,使用ALTER)
-- ============================================================
-- 以下为可选扩展,如果feedback表需要关联需求池
-- ALTER TABLE feedback ADD COLUMN requirement_id INT DEFAULT NULL COMMENT '关联需求ID';
-- ALTER TABLE feedback ADD COLUMN keyword VARCHAR(100) DEFAULT NULL COMMENT '问题关键词';
-- ALTER TABLE feedback ADD COLUMN sentiment ENUM('positive','neutral','negative') DEFAULT NULL COMMENT '情感分析';

-- ============================================================
-- 初始数据示例
-- ============================================================
INSERT INTO requirement_pool (title, description, source, category, priority, status, user_count, estimated_hours, assignee) VALUES
('优化景点详情页加载速度', '当前详情页加载较慢,需要优化图片懒加载和接口合并', 'user_feedback', 'scenic', 'P1', 'approved', 15, 8, 'zhangsan'),
('增加订单取消自动退款', '用户取消订单后应自动触发退款,无需人工处理', 'user_feedback', 'order', 'P0', 'approved', 28, 16, 'lisi'),
('首页增加智能推荐模块', '根据用户浏览历史推荐景点和酒店', 'internal', 'recommend', 'P2', 'pending', 12, 40, NULL),
('优化搜索结果准确性', '用户反馈搜索到的结果与关键词相关性低', 'user_feedback', 'search', 'P1', 'in_progress', 22, 24, 'wangwu');

-- ============================================================
-- 常用查询示例
-- ============================================================

-- 查询TOP待办需求(按优先级+投票排序)
-- SELECT 
--   id,
--   title,
--   priority,
--   user_count,
--   estimated_hours,
--   assignee,
--   CASE priority
--     WHEN 'P0' THEN 100
--     WHEN 'P1' THEN 70
--     WHEN 'P2' THEN 40
--     WHEN 'P3' THEN 10
--   END + user_count * 5 as score
-- FROM requirement_pool
-- WHERE status IN ('approved', 'in_progress')
-- ORDER BY score DESC;

-- 查询需求统计
-- SELECT 
--   status,
--   COUNT(*) as count
-- FROM requirement_pool
-- GROUP BY status;

-- 查询延期需求
-- SELECT 
--   id,
--   title,
--   target_date,
--   DATEDIFF(target_date, CURRENT_DATE) as days_left
-- FROM requirement_pool
-- WHERE status IN ('in_progress', 'testing')
--   AND target_date < CURRENT_DATE;
