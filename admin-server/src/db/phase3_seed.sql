INSERT IGNORE INTO knowledge_base (title, category, content, tags, sort, status) VALUES
('景区游览指南', 'guide', '<p>欢迎来到智慧旅游景区！本指南将帮助您更好地规划游览行程。</p><p>建议游览时间：2-4小时</p><p>开放时间：8:00-18:00</p>', '["游览","入门"]', 1, 1),
('历史文化介绍', 'history', '<p>本景区历史悠久，可追溯至唐朝年间。</p><p>景区内有多处历史遗迹值得一看。</p>', '["历史","文化"]', 2, 1),
('特色美食推荐', 'tips', '<p>景区周边有多家特色餐厅，推荐尝试当地特色美食。</p>', '["美食","推荐"]', 3, 1);

INSERT IGNORE INTO faq (question, answer, category, sort, status) VALUES
('开放时间是什么时候？', '景区开放时间为每日8:00-18:00，17:30停止入园。', 'general', 1, 1),
('门票价格是多少？', '门票价格根据季节和票种有所不同，请查看具体景点详情。成人票平日120元，周末150元。', 'ticket', 2, 1),
('可以退票吗？', '未使用的门票可在游玩日前一天申请退票，收取10%手续费。当天不可退。', 'refund', 3, 1),
('有停车场吗？', '景区设有大型停车场，小型车停车费20元/次，大型车40元/次。', 'general', 4, 1),
('可以带宠物吗？', '除导盲犬外，其他宠物禁止入园。', 'general', 5, 1);

INSERT IGNORE INTO user_guides (title, subtitle, content, category, icon, sort, status) VALUES
('新手入门', '第一次来？先看看这个', '<p>欢迎来到我们的智慧旅游平台！本文将帮助您快速上手。</p><p>1. 注册账号<br>2. 浏览景点<br>3. 预订门票<br>4. 核销入园</p>', 'guide', 'compass', 1, 1),
('门票预订指南', '如何预订门票', '<p>预订门票非常简单：<br>1. 选择景点<br>2. 选择票种<br>3. 填写信息<br>4. 支付完成</p>', 'guide', 'ticket', 2, 1),
('退款政策', '了解退款规则', '<p>1. 游玩日前一天可申请退款<br>2. 收取10%手续费<br>3. 当日不可退款<br>4. 特殊情况可联系客服</p>', 'policy', 'info', 3, 1);

INSERT IGNORE INTO guide_routes (name, description, distance, duration, difficulty, suitable_for, spots, tips, sort, status) VALUES
('经典全景路线', '涵盖景区主要景点的经典路线，适合首次来访游客', 3.5, 180, 'easy', '所有游客', '[{"spot_id":1,"order":1,"name":"入口广场","latitude":30.5728,"longitude":114.2725,"arrive_time":"09:00","stay_minutes":20},{"spot_id":2,"order":2,"name":"主景观区","latitude":30.5735,"longitude":114.2730,"arrive_time":"09:30","stay_minutes":60}]', '建议早上9点入园，避开人流高峰。带好防晒用品和饮用水。', 1, 1),
('深度体验路线', '适合时间充裕想要深度游览的游客', 5.2, 300, 'normal', '深度游爱好者', '[{"spot_id":4,"order":1,"name":"入口广场","latitude":30.5728,"longitude":114.2725,"arrive_time":"08:30","stay_minutes":30},{"spot_id":5,"order":2,"name":"历史遗迹区","latitude":30.5750,"longitude":114.2740,"arrive_time":"09:10","stay_minutes":90}]', '部分路段较为陡峭，建议穿舒适的运动鞋。', 2, 1);

INSERT IGNORE INTO audio_guides (spot_id, spot_name, title, audio_url, duration, script, sort, status) VALUES
(1, '入口广场', '入口广场语音介绍', '/uploads/audio/entrance.mp3', 120, '欢迎来到景区入口广场，这里是游览的起点...', 1, 1),
(2, '主景观区', '主景观区深度讲解', '/uploads/audio/main.mp3', 300, '现在我们来到主景观区，这是整个景区最核心的景点...', 2, 1);

INSERT IGNORE INTO notices (title, content, type, status, publish_time) VALUES
('欢迎使用智慧旅游平台', '欢迎来到我们的智慧旅游服务平台，祝您旅途愉快！', 'system', 1, NOW()),
('景区最新活动', '即日起至月底，门票8折优惠，欢迎预订！', 'activity', 1, NOW());
