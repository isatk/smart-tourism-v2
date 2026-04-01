<?php
/**
 * TripStar AI旅行模块 - 100条模拟数据
 * 涵盖：景点、酒店、餐厅、路线、游记、用户问题
 */

// ============ 1. 景点数据 (30条) ============
$attractions = [
    ['id' => 1, 'name' => '故宫', 'city' => '北京', 'type' => '景区', 'rating' => 4.8, 'price' => 60, 'open_time' => '08:30-17:00', 'suggested_duration' => 4, 'tags' => '历史,文化,必打卡'],
    ['id' => 2, 'name' => '长城', 'city' => '北京', 'type' => '景区', 'rating' => 4.7, 'price' => 45, 'open_time' => '07:00-18:00', 'suggested_duration' => 5, 'tags' => '历史,徒步,壮观'],
    ['id' => 3, 'name' => '西湖', 'city' => '杭州', 'type' => '景区', 'rating' => 4.9, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 6, 'tags' => '风景,浪漫,散步'],
    ['id' => 4, 'name' => '灵隐寺', 'city' => '杭州', 'type' => '景区', 'rating' => 4.6, 'price' => 75, 'open_time' => '07:00-18:00', 'suggested_duration' => 3, 'tags' => '寺庙,祈福,素斋'],
    ['id' => 5, 'name' => '迪士尼乐园', 'city' => '上海', 'type' => '主题乐园', 'rating' => 4.7, 'price' => 399, 'open_time' => '09:00-21:00', 'suggested_duration' => 8, 'tags' => '亲子,娱乐,表演'],
    ['id' => 6, 'name' => '外滩', 'city' => '上海', 'type' => '景区', 'rating' => 4.6, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 3, 'tags' => '夜景,拍照,繁华'],
    ['id' => 7, 'name' => '东方明珠', 'city' => '上海', 'type' => '地标', 'rating' => 4.5, 'price' => 180, 'open_time' => '09:00-21:00', 'suggested_duration' => 2, 'tags' => '观光,夜景,地标'],
    ['id' => 8, 'name' => '张家界国家森林公园', 'city' => '张家界', 'type' => '景区', 'rating' => 4.8, 'price' => 225, 'open_time' => '07:00-18:00', 'suggested_duration' => 2, 'tags' => '自然,徒步,奇观'],
    ['id' => 9, 'name' => '天门山', 'city' => '张家界', 'type' => '景区', 'rating' => 4.7, 'price' => 219, 'open_time' => '08:00-18:00', 'suggested_duration' => 5, 'tags' => '玻璃栈道,索道,刺激'],
    ['id' => 10, 'name' => '凤凰古城', 'city' => '湘西', 'type' => '古城', 'rating' => 4.5, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 6, 'tags' => '夜景,苗族,风情'],
    ['id' => 11, 'name' => '九寨沟', 'city' => '九寨沟', 'type' => '景区', 'rating' => 4.9, 'price' => 169, 'open_time' => '08:00-17:00', 'suggested_duration' => 2, 'tags' => '彩池,瀑布,秋色'],
    ['id' => 12, 'name' => '峨眉山', 'city' => '峨眉山', 'type' => '景区', 'rating' => 4.8, 'price' => 160, 'open_time' => '06:00-18:00', 'suggested_duration' => 2, 'tags' => '佛教,云海,日出'],
    ['id' => 13, 'name' => '鼓浪屿', 'city' => '厦门', 'type' => '岛屿', 'rating' => 4.6, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 5, 'tags' => '小资,文艺,海岛'],
    ['id' => 14, 'name' => '普陀山', 'city' => '舟山', 'type' => '景区', 'rating' => 4.7, 'price' => 120, 'open_time' => '06:00-18:00', 'suggested_duration' => 4, 'tags' => '佛教,海岛,祈福'],
    ['id' => 15, 'name' => '黄山', 'city' => '黄山', 'type' => '景区', 'rating' => 4.9, 'price' => 150, 'open_time' => '06:30-17:30', 'suggested_duration' => 2, 'tags' => '日出,云海,奇松'],
    ['id' => 16, 'name' => '漓江', 'city' => '桂林', 'type' => '景区', 'rating' => 4.8, 'price' => 210, 'open_time' => '07:30-17:30', 'suggested_duration' => 1, 'tags' => '漓江,竹筏,山水'],
    ['id' => 17, 'name' => '阳朔西街', 'city' => '桂林', 'type' => '街区', 'rating' => 4.5, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 4, 'tags' => '夜生活,酒吧,美食'],
    ['id' => 18, 'name' => '丽江古城', 'city' => '丽江', 'type' => '古城', 'rating' => 4.6, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 6, 'tags' => '纳西,古城,艳遇'],
    ['id' => 19, 'name' => '玉龙雪山', 'city' => '丽江', 'type' => '景区', 'rating' => 4.7, 'price' => 130, 'open_time' => '06:30-18:00', 'suggested_duration' => 5, 'tags' => '雪山,冰川,蓝月谷'],
    ['id' => 20, 'name' => '大理古城', 'city' => '大理', 'type' => '古城', 'rating' => 4.5, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 5, 'tags' => '洱海,白族,文艺'],
    ['id' => 21, 'name' => '秦始皇兵马俑', 'city' => '西安', 'type' => '景区', 'rating' => 4.8, 'price' => 120, 'open_time' => '08:30-18:00', 'suggested_duration' => 3, 'tags' => '历史,世界奇迹'],
    ['id' => 22, 'name' => '华清宫', 'city' => '西安', 'type' => '景区', 'rating' => 4.5, 'price' => 120, 'open_time' => '07:00-18:00', 'suggested_duration' => 3, 'tags' => '温泉,历史,杨贵妃'],
    ['id' => 23, 'name' => '华山', 'city' => '渭南', 'type' => '景区', 'rating' => 4.7, 'price' => 160, 'open_time' => '08:00-18:00', 'suggested_duration' => 1, 'tags' => '险峰,索道,日出'],
    ['id' => 24, 'name' => '塔尔寺', 'city' => '西宁', 'type' => '寺庙', 'rating' => 4.7, 'price' => 70, 'open_time' => '08:00-17:00', 'suggested_duration' => 3, 'tags' => '藏传佛教,艺术'],
    ['id' => 25, 'name' => '青海湖', 'city' => '青海', 'type' => '湖泊', 'rating' => 4.9, 'price' => 90, 'open_time' => '全天', 'suggested_duration' => 2, 'tags' => '日出,油菜花,环湖'],
    ['id' => 26, 'name' => '敦煌莫高窟', 'city' => '敦煌', 'type' => '景区', 'rating' => 4.9, 'price' => 238, 'open_time' => '08:00-18:00', 'suggested_duration' => 4, 'tags' => '壁画,佛教艺术'],
    ['id' => 27, 'name' => '呼伦贝尔大草原', 'city' => '呼伦贝尔', 'type' => '草原', 'rating' => 4.8, 'price' => 0, 'open_time' => '全天', 'suggested_duration' => 3, 'tags' => '草原,骑马,蒙古包'],
    ['id' => 28, 'name' => '长白山', 'city' => '延边', 'type' => '景区', 'rating' => 4.7, 'price' => 125, 'open_time' => '06:30-16:00', 'suggested_duration' => 2, 'tags' => '天池,滑雪,温泉'],
    ['id' => 29, 'name' => '趵突泉', 'city' => '济南', 'type' => '景区', 'rating' => 4.6, 'price' => 40, 'open_time' => '07:00-19:00', 'suggested_duration' => 2, 'tags' => '泉水,园林'],
    ['id' => 30, 'name' => '乌镇', 'city' => '桐乡', 'type' => '古镇', 'rating' => 4.6, 'price' => 110, 'open_time' => '09:00-22:00', 'suggested_duration' => 4, 'tags' => '水乡,夜景,民俗']
];

// ============ 2. 酒店数据 (20条) ============
$hotels = [
    ['id' => 1, 'name' => '北京饭店', 'city' => '北京', 'type' => '五星', 'rating' => 4.7, 'price' => 880, 'breakfast' => true, 'pool' => true, 'location' => '东城区'],
    ['id' => 2, 'name' => '长城脚下的公社', 'city' => '北京', 'type' => '特色', 'rating' => 4.8, 'price' => 1580, 'breakfast' => true, 'pool' => true, 'location' => '延庆区'],
    ['id' => 3, 'name' => '西湖国宾馆', 'city' => '杭州', 'type' => '五星', 'rating' => 4.9, 'price' => 1280, 'breakfast' => true, 'pool' => true, 'location' => '西湖区'],
    ['id' => 4, 'name' => '雷迪森庄园', 'city' => '杭州', 'type' => '四星', 'rating' => 4.6, 'price' => 580, 'breakfast' => true, 'pool' => false, 'location' => '西湖区'],
    ['id' => 5, 'name' => '上海外滩悦榕庄', 'city' => '上海', 'type' => '五星', 'rating' => 4.9, 'price' => 2680, 'breakfast' => true, 'pool' => true, 'location' => '黄浦区'],
    ['id' => 6, 'name' => '上海迪士尼乐园酒店', 'city' => '上海', 'type' => '主题', 'rating' => 4.8, 'price' => 1650, 'breakfast' => true, 'pool' => true, 'location' => '浦东新区'],
    ['id' => 7, 'name' => '张家界禾田居度假酒店', 'city' => '张家界', 'type' => '度假', 'rating' => 4.7, 'price' => 680, 'breakfast' => true, 'pool' => true, 'location' => '武陵源区'],
    ['id' => 8, 'name' => '凤凰古城客栈', 'city' => '湘西', 'type' => '民宿', 'rating' => 4.5, 'price' => 280, 'breakfast' => false, 'pool' => false, 'location' => '凤凰县'],
    ['id' => 9, 'name' => '九寨沟天堂洲际大酒店', 'city' => '九寨沟', 'type' => '五星', 'rating' => 4.8, 'price' => 980, 'breakfast' => true, 'pool' => true, 'location' => '漳扎镇'],
    ['id' => 10, 'name' => '峨眉山温泉饭店', 'city' => '峨眉山', 'type' => '度假', 'rating' => 4.6, 'price' => 580, 'breakfast' => true, 'pool' => true, 'location' => '峨眉山景区'],
    ['id' => 11, 'name' => '鼓浪屿林氏府公馆', 'city' => '厦门', 'type' => '特色', 'rating' => 4.8, 'price' => 880, 'breakfast' => true, 'pool' => false, 'location' => '思明区'],
    ['id' => 12, 'name' => '黄山狮子林大酒店', 'city' => '黄山', 'type' => '五星', 'rating' => 4.7, 'price' => 780, 'breakfast' => true, 'pool' => false, 'location' => '汤口镇'],
    ['id' => 13, 'name' => '桂林香格里拉大酒店', 'city' => '桂林', 'type' => '五星', 'rating' => 4.7, 'price' => 680, 'breakfast' => true, 'pool' => true, 'location' => '象山区'],
    ['id' => 14, 'name' => '丽江大研安缦酒店', 'city' => '丽江', 'type' => '五星', 'rating' => 4.9, 'price' => 1980, 'breakfast' => true, 'pool' => true, 'location' => '古城区'],
    ['id' => 15, 'name' => '大理洱海天域英迪格酒店', 'city' => '大理', 'type' => '五星', 'rating' => 4.8, 'price' => 880, 'breakfast' => true, 'pool' => false, 'location' => '洱海边'],
    ['id' => 16, 'name' => '西安威斯汀大酒店', 'city' => '西安', 'type' => '五星', 'rating' => 4.7, 'price' => 780, 'breakfast' => true, 'pool' => true, 'location' => '新城区'],
    ['id' => 17, 'name' => '敦煌宾馆', 'city' => '敦煌', 'type' => '四星', 'rating' => 4.6, 'price' => 480, 'breakfast' => true, 'pool' => false, 'location' => '市中心'],
    ['id' => 18, 'name' => '呼伦贝尔草原蒙古包', 'city' => '呼伦贝尔', 'type' => '特色', 'rating' => 4.5, 'price' => 380, 'breakfast' => true, 'pool' => false, 'location' => '草原区'],
    ['id' => 19, 'name' => '长白山温泉皇冠假日酒店', 'city' => '延边', 'type' => '五星', 'rating' => 4.8, 'price' => 980, 'breakfast' => true, 'pool' => true, 'location' => '池北区'],
    ['id' => 20, 'name' => '济南香格里拉大酒店', 'city' => '济南', 'type' => '五星', 'rating' => 4.7, 'price' => 680, 'breakfast' => true, 'pool' => true, 'location' => '历下区']
];

// ============ 3. 餐厅数据 (20条) ============
$restaurants = [
    ['id' => 1, 'name' => '全聚德烤鸭店', 'city' => '北京', 'type' => '北京菜', 'rating' => 4.6, 'price' => 150, 'specialty' => '北京烤鸭'],
    ['id' => 2, 'name' => '东来顺涮肉', 'city' => '北京', 'type' => '火锅', 'rating' => 4.5, 'price' => 120, 'specialty' => '铜锅涮肉'],
    ['id' => 3, 'name' => '外婆家', 'city' => '杭州', 'type' => '浙江菜', 'rating' => 4.6, 'price' => 80, 'specialty' => '东坡肉'],
    ['id' => 4, 'name' => '知味观', 'city' => '杭州', 'type' => '浙江菜', 'rating' => 4.7, 'price' => 100, 'specialty' => '小笼包'],
    ['id' => 5, 'name' => '南翔馒头店', 'city' => '上海', 'type' => '小吃', 'rating' => 4.5, 'price' => 60, 'specialty' => '小笼包'],
    ['id' => 6, 'name' => '绿波廊', 'city' => '上海', 'type' => '上海菜', 'rating' => 4.6, 'price' => 200, 'specialty' => '本帮菜'],
    ['id' => 7, 'name' => '湘菜馆', 'city' => '湘西', 'type' => '湘菜', 'rating' => 4.5, 'price' => 80, 'specialty' => '剁椒鱼头'],
    ['id' => 8, 'name' => '川菜馆', 'city' => '成都', 'type' => '川菜', 'rating' => 4.7, 'price' => 100, 'specialty' => '麻婆豆腐'],
    ['id' => 9, 'name' => '粤菜馆', 'city' => '广州', 'type' => '粤菜', 'rating' => 4.8, 'price' => 150, 'specialty' => '白切鸡'],
    ['id' => 10, 'name' => '鼎泰丰', 'city' => '台北', 'type' => '小吃', 'rating' => 4.7, 'price' => 120, 'specialty' => '小笼包'],
    ['id' => 11, 'name' => '沙县小吃', 'city' => '沙县', 'type' => '小吃', 'rating' => 4.3, 'price' => 30, 'specialty' => '拌面'],
    ['id' => 12, 'name' => '兰州拉面', 'city' => '兰州', 'type' => '面食', 'rating' => 4.5, 'price' => 25, 'specialty' => '牛肉拉面'],
    ['id' => 13, 'name' => '海底捞火锅', 'city' => '全国', 'type' => '火锅', 'rating' => 4.8, 'price' => 150, 'specialty' => '川味火锅'],
    ['id' => 14, 'name' => '西贝莜面村', 'city' => '全国', 'type' => '西北菜', 'rating' => 4.6, 'price' => 90, 'specialty' => '莜面'],
    ['id' => 15, 'name' => '绿茶餐厅', 'city' => '杭州', 'type' => '浙江菜', 'rating' => 4.5, 'price' => 70, 'specialty' => '东坡肉'],
    ['id' => 16, 'name' => '避风塘', 'city' => '深圳', 'type' => '粤菜', 'rating' => 4.6, 'price' => 120, 'specialty' => '早茶'],
    ['id' => 17, 'name' => '呷哺呷哺', 'city' => '全国', 'type' => '快餐', 'rating' => 4.4, 'price' => 50, 'specialty' => '小火锅'],
    ['id' => 18, 'name' => '雕爷牛腩', 'city' => '北京', 'type' => '创意菜', 'rating' => 4.5, 'price' => 180, 'specialty' => '牛腩'],
    ['id' => 19, 'name' => '楼外楼', 'city' => '杭州', 'type' => '浙江菜', 'rating' => 4.6, 'price' => 150, 'specialty' => '西湖醋鱼'],
    ['id' => 20, 'name' => '文昌鸡饭店', 'city' => '海南', 'type' => '海南菜', 'rating' => 4.5, 'price' => 80, 'specialty' => '文昌鸡']
];

// ============ 4. 旅游路线数据 (15条) ============
$routes = [
    ['id' => 1, 'name' => '北京3日经典游', 'city' => '北京', 'days' => 3, 'difficulty' => '轻松', 'price' => 1200, 'highlights' => '故宫,长城,颐和园,天坛'],
    ['id' => 2, 'name' => '北京5日深度游', 'city' => '北京', 'days' => 5, 'difficulty' => '适中', 'price' => 2000, 'highlights' => '故宫,长城,颐和园,天坛,圆明园,鸟巢'],
    ['id' => 3, 'name' => '杭州西湖2日游', 'city' => '杭州', 'days' => 2, 'difficulty' => '轻松', 'price' => 600, 'highlights' => '西湖,灵隐寺,宋城,河坊街'],
    ['id' => 4, 'name' => '华东五市10日游', 'city' => '华东', 'days' => 10, 'difficulty' => '适中', 'price' => 3500, 'highlights' => '上海,杭州,苏州,南京,无锡'],
    ['id' => 5, 'name' => '张家界3日游', 'city' => '张家界', 'days' => 3, 'difficulty' => '较累', 'price' => 1100, 'highlights' => '天门山,森林公园,黄龙洞'],
    ['id' => 6, 'name' => '云南6日环线', 'city' => '云南', 'days' => 6, 'difficulty' => '适中', 'price' => 2800, 'highlights' => '昆明,大理,丽江,香格里拉'],
    ['id' => 7, 'name' => '厦门4日休闲游', 'city' => '厦门', 'days' => 4, 'difficulty' => '轻松', 'price' => 1400, 'highlights' => '鼓浪屿,南普陀寺,环岛路,曾厝垵'],
    ['id' => 8, 'name' => '桂林山水3日游', 'city' => '桂林', 'days' => 3, 'difficulty' => '轻松', 'price' => 900, 'highlights' => '漓江,阳朔,象鼻山,银子岩'],
    ['id' => 9, 'name' => '西安古都4日游', 'city' => '西安', 'days' => 4, 'difficulty' => '轻松', 'price' => 1300, 'highlights' => '兵马俑,华清宫,城墙,大雁塔'],
    ['id' => 10, 'name' => '四川8日环线', 'city' => '四川', 'days' => 8, 'difficulty' => '较累', 'price' => 3200, 'highlights' => '成都,九寨沟,峨眉山,乐山大佛'],
    ['id' => 11, 'name' => '西藏7日朝圣之旅', 'city' => '西藏', 'days' => 7, 'difficulty' => '很累', 'price' => 6500, 'highlights' => '布达拉宫,大昭寺,纳木错,羊卓雍错'],
    ['id' => 12, 'name' => '青海甘肃8日大环线', 'city' => '西北', 'days' => 8, 'difficulty' => '较累', 'price' => 3800, 'highlights' => '青海湖,茶卡盐湖,敦煌莫高窟,嘉峪关'],
    ['id' => 13, 'name' => '呼伦贝尔5日草原游', 'city' => '呼伦贝尔', 'days' => 5, 'difficulty' => '轻松', 'price' => 1800, 'highlights' => '草原,额尔古纳,满洲里,敖鲁古雅'],
    ['id' => 14, 'name' => '黄山宏村3日游', 'city' => '黄山', 'days' => 3, 'difficulty' => '适中', 'price' => 950, 'highlights' => '黄山,宏村,西递,屯溪老街'],
    ['id' => 15, 'name' => '青岛烟台威海5日游', 'city' => '山东', 'days' => 5, 'difficulty' => '轻松', 'price' => 1600, 'highlights' => '栈桥,崂山,蓬莱阁,刘公岛']
];

// ============ 5. 用户问答数据 (15条) ============
$user_questions = [
    ['id' => 1, 'question' => '北京3日游推荐路线', 'intent' => 'route', 'city' => '北京', 'days' => 3],
    ['id' => 2, 'question' => '带老人去哪旅游比较好', 'intent' => 'recommend', 'tags' => '老人,休闲'],
    ['id' => 3, 'question' => '亲子游推荐', 'intent' => 'recommend', 'tags' => '亲子,儿童'],
    ['id' => 4, 'question' => '张家界门票多少钱', 'intent' => 'price', 'city' => '张家界', 'type' => '门票'],
    ['id' => 5, 'question' => '西湖怎么去最方便', 'intent' => 'traffic', 'city' => '杭州'],
    ['id' => 6, 'question' => '需要提前预约吗', 'intent' => 'booking', 'type' => '预约'],
    ['id' => 7, 'question' => '有什么好吃的推荐', 'intent' => 'food', 'city' => '成都'],
    ['id' => 8, 'question' => '住宿推荐', 'intent' => 'hotel', 'city' => '大理'],
    ['id' => 9, 'question' => '天气怎么样', 'intent' => 'weather', 'city' => '厦门'],
    ['id' => 10, 'question' => '需要带什么衣服', 'intent' => 'prepare', 'city' => '西藏'],
    ['id' => 11, 'question' => '高原反应怎么办', 'intent' => 'tips', 'city' => '西藏'],
    ['id' => 12, 'question' => '有哪些景点', 'intent' => 'attractions', 'city' => '西安'],
    ['id' => 13, 'question' => '几月份去最好', 'intent' => 'season', 'city' => '九寨沟'],
    ['id' => 14, 'question' => '可以带宠物吗', 'intent' => 'policy', 'type' => '宠物'],
    ['id' => 15, 'question' => '有学生票吗', 'intent' => 'ticket', 'type' => '优惠票']
];

// ============ 6. 客流数据 (模拟7天) ============
$flow_data = [
    ['date' => '2026-03-25', 'city' => '北京', 'total_visitors' => 285600, 'peak_hour' => '10:00-12:00', 'avg_stay' => 4.5],
    ['date' => '2026-03-26', 'city' => '北京', 'total_visitors' => 292400, 'peak_hour' => '10:00-12:00', 'avg_stay' => 4.6],
    ['date' => '2026-03-27', 'city' => '北京', 'total_visitors' => 305800, 'peak_hour' => '11:00-13:00', 'avg_stay' => 4.7],
    ['date' => '2026-03-28', 'city' => '北京', 'total_visitors' => 278900, 'peak_hour' => '10:00-12:00', 'avg_stay' => 4.4],
    ['date' => '2026-03-29', 'city' => '北京', 'total_visitors' => 268500, 'peak_hour' => '10:00-12:00', 'avg_stay' => 4.3],
    ['date' => '2026-03-30', 'city' => '北京', 'total_visitors' => 318600, 'peak_hour' => '11:00-14:00', 'avg_stay' => 4.8],
    ['date' => '2026-03-31', 'city' => '北京', 'total_visitors' => 335200, 'peak_hour' => '11:00-15:00', 'avg_stay' => 5.0]
];

// ============ 输出统计 ============
echo "=== TripStar模拟数据统计 ===\n\n";
echo "1. 景点数据: " . count($attractions) . "条\n";
echo "2. 酒店数据: " . count($hotels) . "条\n";
echo "3. 餐厅数据: " . count($restaurants) . "条\n";
echo "4. 旅游路线: " . count($routes) . "条\n";
echo "5. 用户问答: " . count($user_questions) . "条\n";
echo "6. 客流数据: " . count($flow_data) . "条\n";
echo "\n总计: " . (count($attractions) + count($hotels) + count($restaurants) + count($routes) + count($user_questions) + count($flow_data)) . "条\n";

// 保存为JSON
$data = [
    'attractions' => $attractions,
    'hotels' => $hotels,
    'restaurants' => $restaurants,
    'routes' => $routes,
    'user_questions' => $user_questions,
    'flow_data' => $flow_data
];

file_put_contents(__DIR__ . '/tripstar_mock_data.json', json_encode($data, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT));
echo "\n数据已保存到: tripstar_mock_data.json\n";
