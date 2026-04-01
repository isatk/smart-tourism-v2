/**
 * Complete test data seeder for 智慧旅游项目
 * Ensures ALL fields are populated with complete data
 */
const mysql = require('mysql2/promise');

const dbConfig = {
  host: 'localhost',
  port: 3306,
  user: 'root',
  password: 'root',
  database: 'tourist_db',
  waitForConnections: true,
  connectionLimit: 10,
  charset: 'utf8mb4'
};

const now = () => new Date().toISOString().slice(0, 19).replace('T', ' ');

// Image paths (relative to server root, used in URL construction)
const IMG = {
  attractions: {
    gugong:      '/uploads/images/attractions/gugong.jpg',
    greatwall:   '/uploads/images/attractions/greatwall.jpg',
    summerpalace:'/uploads/images/attractions/summerpalace.jpg',
    tiantan:     '/uploads/images/attractions/tiantan.jpg',
    yuanning:    '/uploads/images/attractions/yuanning.jpg'
  },
  hotels: {
    hotel1: '/uploads/images/hotels/hotel1.jpg',
    hotel2: '/uploads/images/hotels/hotel2.jpg',
    hotel4: '/uploads/images/hotels/hotel4.jpg'
  },
  restaurants: {
    food1: '/uploads/images/restaurants/food1.jpg',
    food2: '/uploads/images/restaurants/food2.jpg',
    food3: '/uploads/images/restaurants/food3.jpg'
  },
  banners: {
    banner1: '/uploads/images/banners/banner1.jpg',
    banner2: '/uploads/images/banners/banner2.jpg',
    banner3: '/uploads/images/banners/banner3.jpg'
  }
};

async function seed() {
  const conn = await mysql.createConnection(dbConfig);
  console.log('✅ Connected to database');

  const t = now();

  // =====================================================
  // 1. ATTRACTIONS (5 records - complete all fields)
  // =====================================================
  console.log('\n📍 Inserting attractions...');
  await conn.execute('DELETE FROM attractions');
  
  const attractions = [
    {
      name: '故宫博物院',
      location: '北京市东城区景山前街4号',
      latitude: 39.916527,
      longitude: 116.397128,
      rating: 4.8,
      reviews: 25680,
      price: 60.00,
      open_time: '08:30-17:00（旺季延至17:30）',
      description: '故宫博物院又名紫禁城，是世界上现存规模最大、保存最为完整的木质结构古建筑之一。占地面积72万平方米，建筑面积约15万平方米，是明清两代的皇家宫殿，被誉为"世界五大宫"之首。',
      tags: JSON.stringify(['历史', '文化', '世界遗产', '博物馆', '古建筑']),
      cover: IMG.attractions.gugong,
      images: JSON.stringify([
        IMG.attractions.gugong,
        IMG.attractions.gugong,
        IMG.attractions.gugong
      ]),
      facilities: JSON.stringify(['停车场', '免费WiFi', '母婴室', '轮椅租赁', '语音导览', '行李寄存', '洗手间', '餐饮服务']),
      notice: '1. 请携带有效身份证件入园\n2. 宠物禁止入园\n3. 请勿在宫殿内吸烟\n4. 禁止使用无人机拍摄\n5. 建议提前在线预约门票',
      status: 'active',
      sort: 1
    },
    {
      name: '八达岭长城',
      location: '北京市延庆区八达岭镇八达岭长城旅游区',
      latitude: 40.455162,
      longitude: 116.560383,
      rating: 4.7,
      reviews: 18950,
      price: 40.00,
      open_time: '06:30-19:00（夏季）08:30-17:00（冬季）',
      description: '八达岭长城是万里长城的精华所在，位于军都山关沟古道北口，是明长城的一个隘口。八达岭长城史称"天下九塞"之一，是接待中外游客最多的长城景区，以其雄伟壮观著称于世。',
      tags: JSON.stringify(['历史', '自然', '世界遗产', '户外', '徒步']),
      cover: IMG.attractions.greatwall,
      images: JSON.stringify([
        IMG.attractions.greatwall,
        IMG.attractions.greatwall,
        IMG.attractions.greatwall
      ]),
      facilities: JSON.stringify(['停车场', '观光车', '缆车索道', '游客中心', '餐厅', '纪念品商店', '医疗站']),
      notice: '1. 请穿着舒适的徒步鞋\n2. 建议携带防晒用品和饮用水\n3. 旺季建议提前购票\n4. 部分路段陡峭，请注意安全\n5. 禁止在城墙上吸烟',
      status: 'active',
      sort: 2
    },
    {
      name: '颐和园',
      location: '北京市海淀区新建宫门路19号',
      latitude: 39.999594,
      longitude: 116.275321,
      rating: 4.6,
      reviews: 16880,
      price: 30.00,
      open_time: '06:00-20:00（旺季）07:00-19:00（淡季）',
      description: '颐和园是中国现存规模最大的皇家园林，以昆明湖、万寿山为主体，集传统造园艺术之大成。园内有长廊、十七孔桥、石舫、佛香阁等著名景点，被誉为"皇家园林博物馆"。',
      tags: JSON.stringify(['园林', '历史', '湖泊', '古典园林', '休闲']),
      cover: IMG.attractions.summerpalace,
      images: JSON.stringify([
        IMG.attractions.summerpalace,
        IMG.attractions.summerpalace,
        IMG.attractions.summerpalace
      ]),
      facilities: JSON.stringify(['停车场', '游船码头', '语音导览', '自行车租赁', '茶室', '餐厅', '母婴室']),
      notice: '1. 建议游玩时间3-4小时\n2. 可乘坐游船游览昆明湖\n3. 请勿投喂湖中游鱼\n4. 旺季人流量大，建议错峰游览\n5. 园内禁止骑行机动车',
      status: 'active',
      sort: 3
    },
    {
      name: '天坛公园',
      location: '北京市东城区天坛路甲1号',
      latitude: 39.882558,
      longitude: 116.410643,
      rating: 4.5,
      reviews: 12530,
      price: 15.00,
      open_time: '06:00-21:00（大门开放）07:00-17:00（景点开放）',
      description: '天坛是明清两代帝王祭祀皇天、祈五谷丰登的场所，是世界上最大的祭天建筑群。主体建筑祈年殿、圜丘坛、皇穹宇等充分体现了中国古代天人合一的哲学思想。',
      tags: JSON.stringify(['历史', '建筑', '祭祀', '公园', '世界遗产']),
      cover: IMG.attractions.tiantan,
      images: JSON.stringify([
        IMG.attractions.tiantan,
        IMG.attractions.tiantan,
        IMG.attractions.tiantan
      ]),
      facilities: JSON.stringify(['停车场', '公共卫生间', '游客服务中心', '纪念品商店']),
      notice: '1. 建议游玩时间2-3小时\n2. 早晨有晨练市民，建议7点前入园\n3. 皇穹宇需单独购票\n4. 请保持安静，不要大声喧哗\n5. 禁止宠物入园',
      status: 'active',
      sort: 4
    },
    {
      name: '圆明园遗址公园',
      location: '北京市海淀区清华西路28号',
      latitude: 39.998634,
      longitude: 116.303385,
      rating: 4.4,
      reviews: 8920,
      price: 10.00,
      open_time: '07:00-21:00（夏季）07:00-19:30（冬季）',
      description: '圆明园是清代著名的皇家园林，有"万园之园"之称。1860年被英法联军焚毁，现为遗址公园，残存的石柱和断壁向人们诉说着那段屈辱的历史，是爱国主义教育基地。',
      tags: JSON.stringify(['历史', '遗址', '遗址公园', '爱国主义教育']),
      cover: IMG.attractions.yuanning,
      images: JSON.stringify([
        IMG.attractions.yuanning,
        IMG.attractions.yuanning,
        IMG.attractions.yuanning
      ]),
      facilities: JSON.stringify(['停车场', '公共卫生间', '游客服务中心', '饮水点', '自行车租赁']),
      notice: '1. 请注意保护文物，不要攀爬遗址\n2. 部分区域无遮阴，请注意防晒\n3. 建议游玩时间2-3小时\n4. 强烈建议配合讲解了解历史\n5. 禁止使用航拍设备',
      status: 'active',
      sort: 5
    }
  ];

  for (const a of attractions) {
    await conn.execute(
      `INSERT INTO attractions (name, location, latitude, longitude, rating, reviews, price, open_time,
       description, tags, cover, images, facilities, notice, status, sort, create_time, update_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [a.name, a.location, a.latitude, a.longitude, a.rating, a.reviews, a.price, a.open_time,
       a.description, a.tags, a.cover, a.images, a.facilities, a.notice, a.status, a.sort, t, t]
    );
  }
  console.log(`  ✅ Inserted ${attractions.length} attractions`);

  // =====================================================
  // 2. TICKET TYPES (3-4 per attraction = 17 records)
  // =====================================================
  console.log('\n🎟️  Inserting ticket types...');
  await conn.execute('DELETE FROM ticket_types');

  const ticketTypes = [
    // 故宫 (attraction_id=1) - 3种票
    { attraction_id: 1, name: '成人票（旺季）', price: 60.00, original_price: 72.00, stock: -1, valid_days: 1, description: '适用于成人游客，旺季使用', refundable: 1 },
    { attraction_id: 1, name: '学生票（旺季）', price: 30.00, original_price: 60.00, stock: -1, valid_days: 1, description: '凭有效学生证入园，限本人使用', refundable: 1 },
    { attraction_id: 1, name: '老人/优待票（旺季）', price: 30.00, original_price: 60.00, stock: -1, valid_days: 1, description: '60周岁及以上老人凭有效证件', refundable: 1 },
    // 八达岭长城 (attraction_id=2) - 4种票
    { attraction_id: 2, name: '成人票', price: 40.00, original_price: 48.00, stock: -1, valid_days: 1, description: '适用于成人游客', refundable: 1 },
    { attraction_id: 2, name: '学生/老人优惠票', price: 20.00, original_price: 40.00, stock: -1, valid_days: 1, description: '凭学生证或老年证享受优惠', refundable: 1 },
    { attraction_id: 2, name: '缆车往返票', price: 100.00, original_price: 120.00, stock: -1, valid_days: 1, description: '含南北段缆车往返一次，省时省力', refundable: 1 },
    { attraction_id: 2, name: '缆车单程票', price: 60.00, original_price: 70.00, stock: -1, valid_days: 1, description: '单程缆车票，可根据体力选择', refundable: 0 },
    // 颐和园 (attraction_id=3) - 3种票
    { attraction_id: 3, name: '成人票（旺季）', price: 30.00, original_price: 36.00, stock: -1, valid_days: 1, description: '适用于成人游客', refundable: 1 },
    { attraction_id: 3, name: '学生票（旺季）', price: 15.00, original_price: 30.00, stock: -1, valid_days: 1, description: '凭有效学生证入园', refundable: 1 },
    { attraction_id: 3, name: '联票（含景点）', price: 60.00, original_price: 80.00, stock: -1, valid_days: 1, description: '含园内所有单独售票景点', refundable: 1 },
    // 天坛公园 (attraction_id=4) - 3种票
    { attraction_id: 4, name: '大门票（旺季）', price: 15.00, original_price: 18.00, stock: -1, valid_days: 1, description: '公园大门票', refundable: 1 },
    { attraction_id: 4, name: '优惠票（旺季）', price: 7.50, original_price: 15.00, stock: -1, valid_days: 1, description: '学生、老人等优惠群体', refundable: 1 },
    { attraction_id: 4, name: '景点通票', price: 34.00, original_price: 45.00, stock: -1, valid_days: 1, description: '含祈年殿、圜丘、皇穹宇、神乐署', refundable: 1 },
    // 圆明园 (attraction_id=5) - 3种票
    { attraction_id: 5, name: '大门票', price: 10.00, original_price: 15.00, stock: -1, valid_days: 1, description: '公园大门票', refundable: 1 },
    { attraction_id: 5, name: '学生票', price: 5.00, original_price: 10.00, stock: -1, valid_days: 1, description: '凭有效学生证', refundable: 1 },
    { attraction_id: 5, name: '优待票', price: 5.00, original_price: 10.00, stock: -1, valid_days: 1, description: '老人、军人等优待群体', refundable: 1 }
  ];

  for (const tt of ticketTypes) {
    await conn.execute(
      `INSERT INTO ticket_types (attraction_id, name, price, original_price, stock, valid_days, description, refundable, status, create_time, update_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)`,
      [tt.attraction_id, tt.name, tt.price, tt.original_price, tt.stock, tt.valid_days, tt.description, tt.refundable, t, t]
    );
  }
  console.log(`  ✅ Inserted ${ticketTypes.length} ticket types`);

  // =====================================================
  // 3. HOTELS (4 records - complete all fields)
  // =====================================================
  console.log('\n🏨 Inserting hotels...');
  await conn.execute('DELETE FROM hotels');

  const hotels = [
    {
      name: '北京王府半岛酒店',
      location: '北京市东城区金宝街8号',
      latitude: 39.9175,
      longitude: 116.4145,
      star: 5,
      rating: 4.9,
      reviews: 3856,
      price: 2580.00,
      description: '位于金宝街的顶级豪华酒店，步行可达王府井步行街，距离故宫、天安门仅10分钟车程。酒店拥有305间品味卓然的客房和套间，配备专属半岛精品店、屡获殊荣的餐厅和豪华轿车服务。',
      tags: JSON.stringify(['豪华五星级', '市中心', '亲子友好', '商务出行', '婚礼庆典']),
      cover: IMG.hotels.hotel1,
      images: JSON.stringify([IMG.hotels.hotel1, IMG.hotels.hotel1, IMG.hotels.hotel1]),
      facilities: JSON.stringify(['免费WiFi', '室内停车场', '恒温游泳池', '健身中心', '水疗中心', '粤菜餐厅', '下午茶餐厅', '商务中心', '会议厅', '管家服务']),
      services: JSON.stringify(['24小时前台', '行李寄存', '机场接送', '礼宾服务', '外币兑换', '干洗熨烫', '儿童托管']),
      status: 'active',
      sort: 1
    },
    {
      name: '北京国际饭店',
      location: '北京市东城区建国门内大街9号',
      latitude: 39.9092,
      longitude: 116.4350,
      star: 5,
      rating: 4.7,
      reviews: 5523,
      price: 980.00,
      description: '建国门地区知名五星级酒店，紧邻北京站和地铁站，交通便利。酒店拥有多种规格客房，配套设施完善，是商务出行和旅游观光的理想选择，曾接待过多国政要和国际组织官员。',
      tags: JSON.stringify(['商务五星级', '地铁沿线', '交通便利', '会议酒店']),
      cover: IMG.hotels.hotel2,
      images: JSON.stringify([IMG.hotels.hotel2, IMG.hotels.hotel2, IMG.hotels.hotel2]),
      facilities: JSON.stringify(['免费WiFi', '高速网络', '健身房', '室内泳池', '中餐厅', '西餐厅', '商务中心', '会议厅', '行政酒廊']),
      services: JSON.stringify(['24小时前台', '行李寄存', '会议室预约', '旅游咨询', '叫醒服务', '外币兑换']),
      status: 'active',
      sort: 2
    },
    {
      name: '北京希尔顿酒店',
      location: '北京市东城区王府井东街8号',
      latitude: 39.9150,
      longitude: 116.4120,
      star: 5,
      rating: 4.6,
      reviews: 4230,
      price: 1200.00,
      description: '位于王府井商业区核心位置，是商务和休闲的理想选择。酒店装修豪华现代，客房温馨舒适，餐饮选择丰富，步行即可到达王府井步行街、故宫等著名景点。',
      tags: JSON.stringify(['连锁品牌', '五星级', '购物区', '亲子友好', '城市观光']),
      cover: IMG.hotels.hotel2,  // using hotel2 image (we only have 3 hotel images)
      images: JSON.stringify([IMG.hotels.hotel2, IMG.hotels.hotel2, IMG.hotels.hotel2]),
      facilities: JSON.stringify(['免费WiFi', '室内游泳池', '健身中心', '中西餐厅', '酒吧', '行政酒廊', '商务中心']),
      services: JSON.stringify(['24小时前台', '礼宾服务', '行李寄存', '机场接送', '儿童看护', '干洗服务']),
      status: 'active',
      sort: 3
    },
    {
      name: '如家酒店（北京天安门广场店）',
      location: '北京市东城区前门东大街16号',
      latitude: 39.9045,
      longitude: 116.4070,
      star: 3,
      rating: 4.3,
      reviews: 8650,
      price: 320.00,
      description: '经济实惠型酒店，靠近天安门广场和前门大街，步行5分钟可达地铁站。房间干净整洁，性价比极高，是预算有限的游客的理想之选。周遭餐饮、购物设施齐全。',
      tags: JSON.stringify(['经济型', '快捷酒店', '天安门附近', '地铁沿线', '性价比']),
      cover: IMG.hotels.hotel4,
      images: JSON.stringify([IMG.hotels.hotel4, IMG.hotels.hotel4, IMG.hotels.hotel4]),
      facilities: JSON.stringify(['免费WiFi', '24小时热水', '独立空调', '电视', '独立卫浴', '停车场']),
      services: JSON.stringify(['24小时前台', '行李寄存', '旅游咨询', '叫早服务']),
      status: 'active',
      sort: 4
    }
  ];

  for (const h of hotels) {
    await conn.execute(
      `INSERT INTO hotels (name, location, latitude, longitude, star, rating, reviews, price, description,
       tags, cover, facilities, services, images, status, sort, create_time, update_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [h.name, h.location, h.latitude, h.longitude, h.star, h.rating, h.reviews, h.price, h.description,
       h.tags, h.cover, h.facilities, h.services, h.images, h.status, h.sort, t, t]
    );
  }
  console.log(`  ✅ Inserted ${hotels.length} hotels`);

  // =====================================================
  // 4. ROOM TYPES (2-3 per hotel = 10 records)
  // =====================================================
  console.log('\n🛏️  Inserting room types...');
  await conn.execute('DELETE FROM room_types');

  const roomTypes = [
    // Hotel 1: 王府半岛酒店 - 3种房型
    { hotel_id: 1, name: '豪华间', price: 2580.00, original_price: 3200.00, stock: -1, area: '30㎡', bed_type: '大床1.8m/双床1.2m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '中央空调', '智能电视', '独立卫浴', '浴缸', 'Mini Bar', '保险箱']), description: '半岛经典豪华配置', refundable: 1 },
    { hotel_id: 1, name: '高级豪华间', price: 3880.00, original_price: 4800.00, stock: -1, area: '45㎡', bed_type: '大床2.0m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '中央空调', '智能电视', '独立卫浴', '浴缸', 'Mini Bar', '胶囊咖啡机', '行政礼遇']), description: '面积更大，行政楼层礼遇', refundable: 1 },
    { hotel_id: 1, name: '行政套房', price: 5880.00, original_price: 7200.00, stock: 5, area: '60㎡', bed_type: '大床2.0m', max_guests: 3, facilities: JSON.stringify(['免费WiFi', '中央空调', '智能电视', '独立卫浴', '浴缸', '独立客厅', 'Mini Bar', '管家服务', '行政酒廊']), description: '独立客厅，管家专属服务', refundable: 1 },
    // Hotel 2: 国际饭店 - 2种房型
    { hotel_id: 2, name: '标准间', price: 980.00, original_price: 1280.00, stock: -1, area: '28㎡', bed_type: '大床1.5m/双床1.1m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '中央空调', '电视', '独立卫浴', '电热水壶']), description: '商务标准配置', refundable: 1 },
    { hotel_id: 2, name: '商务间', price: 1480.00, original_price: 1880.00, stock: -1, area: '38㎡', bed_type: '大床1.8m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '中央空调', '电视', '独立卫浴', '办公桌', '高速网络']), description: '配备商务办公区域', refundable: 1 },
    // Hotel 3: 希尔顿酒店 - 2种房型
    { hotel_id: 3, name: '标准间', price: 1200.00, original_price: 1500.00, stock: -1, area: '30㎡', bed_type: '大床1.6m/双床1.2m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '中央空调', '智能电视', '独立卫浴', '电热水壶']), description: '希尔顿品牌标准配置', refundable: 1 },
    { hotel_id: 3, name: '豪华间', price: 1800.00, original_price: 2200.00, stock: -1, area: '40㎡', bed_type: '大床1.8m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '中央空调', '智能电视', '独立卫浴', '浴缸', '城市景观']), description: '城市景观，升级体验', refundable: 1 },
    // Hotel 4: 如家酒店 - 2种房型
    { hotel_id: 4, name: '经济房', price: 280.00, original_price: 350.00, stock: -1, area: '20㎡', bed_type: '大床1.5m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '空调', '电视', '独立卫浴', '24小时热水']), description: '经济实惠之选', refundable: 1 },
    { hotel_id: 4, name: '舒适房', price: 380.00, original_price: 480.00, stock: -1, area: '25㎡', bed_type: '大床1.8m', max_guests: 2, facilities: JSON.stringify(['免费WiFi', '空调', '电视', '独立卫浴', '24小时热水', '吹风机']), description: '空间更宽敞，设施更全', refundable: 1 }
  ];

  for (const r of roomTypes) {
    await conn.execute(
      `INSERT INTO room_types (hotel_id, name, price, original_price, stock, area, bed_type, max_guests, facilities, images, description, refundable, status, create_time, update_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, '[]', ?, ?, 1, ?, ?)`,
      [r.hotel_id, r.name, r.price, r.original_price, r.stock, r.area, r.bed_type, r.max_guests, r.facilities, r.description, r.refundable, t, t]
    );
  }
  console.log(`  ✅ Inserted ${roomTypes.length} room types`);

  // =====================================================
  // 5. RESTAURANTS (4 records - complete all fields)
  // =====================================================
  console.log('\n🍜 Inserting restaurants...');
  await conn.execute('DELETE FROM restaurants');

  const restaurants = [
    {
      name: '全聚德烤鸭店（前门店）',
      cuisine: '京菜',
      location: '北京市东城区前门大街30号',
      latitude: 39.9040,
      longitude: 116.4075,
      rating: 4.6,
      reviews: 8560,
      price: 200.00,
      open_time: '10:30-22:00',
      description: '全聚德创建于1864年，是中华老字号品牌，以挂炉烤鸭闻名天下。选用北京填鸭为原料，采用传统挂炉工艺烤制，鸭皮酥脆金黄，肉质鲜嫩多汁，是体验正宗北京烤鸭的首选之地。',
      tags: JSON.stringify(['烤鸭', '老字号', '必吃榜', '京菜', '景观餐厅']),
      cover: IMG.restaurants.food1,
      images: JSON.stringify([IMG.restaurants.food1, IMG.restaurants.food1, IMG.restaurants.food1]),
      features: JSON.stringify(['景观餐厅', '包厢', '支持刷卡', '支持外带', '支持外卖', '可承办宴席']),
      status: 'active',
      sort: 1
    },
    {
      name: '东来顺饭庄（王府井店）',
      cuisine: '火锅',
      location: '北京市东城区王府井大街198号',
      latitude: 39.9155,
      longitude: 116.4125,
      rating: 4.5,
      reviews: 6230,
      price: 150.00,
      open_time: '10:00-22:00',
      description: '东来顺始创于1903年，是京城百年老字号，主营正宗北京涮羊肉。选用优质锡盟羊肉，肉质鲜嫩，薄如纸张，入锅即熟。蘸料配方独特，麻酱香浓，是冬日里驱寒暖胃的绝佳选择。',
      tags: JSON.stringify(['涮羊肉', '老字号', '火锅', '京城百年老店', '冬日必吃']),
      cover: IMG.restaurants.food2,
      images: JSON.stringify([IMG.restaurants.food2, IMG.restaurants.food2, IMG.restaurants.food2]),
      features: JSON.stringify(['包厢', '支持外卖', '支持外带', '有团购', '承接团体宴席']),
      status: 'active',
      sort: 2
    },
    {
      name: '老北京炸酱面馆（簋街店）',
      cuisine: '面食',
      location: '北京市东城区簋街24号',
      latitude: 39.9250,
      longitude: 116.4200,
      rating: 4.4,
      reviews: 4120,
      price: 50.00,
      open_time: '08:00-21:00',
      description: '正宗老北京炸酱面馆，还原记忆中的北京味道。面条现抻现煮，炸酱用五花肉和黄酱精心炒制，配以八种新鲜菜码（黄瓜丝、豆芽、青豆、黄丝等），拌匀后香气扑鼻，是体验老北京饮食文化的必去之处。',
      tags: JSON.stringify(['炸酱面', '北京小吃', '地道老北京', '性价比高', '市井美食']),
      cover: IMG.restaurants.food3,
      images: JSON.stringify([IMG.restaurants.food3, IMG.restaurants.food3, IMG.restaurants.food3]),
      features: JSON.stringify(['可外带', '支持外卖', '有团购', '分量足']),
      status: 'active',
      sort: 3
    },
    {
      name: '便宜坊烤鸭店（崇文门店）',
      cuisine: '京菜',
      location: '北京市东城区崇文门外大街甲2号哈德门广场B2层',
      latitude: 39.8980,
      longitude: 116.4200,
      rating: 4.5,
      reviews: 5230,
      price: 180.00,
      open_time: '11:00-21:30',
      description: '便宜坊创于明代永乐十四年（1416年），是焖炉烤鸭的代表品牌，与挂炉烤鸭的全聚德并称"京城双壁"。焖炉烤鸭不见明火，以炉壁余温焖制而成，鸭肉更加鲜嫩，鸭皮保留了更多油脂，口感独特。',
      tags: JSON.stringify(['焖炉烤鸭', '老字号', '京菜', '历史悠久', '必吃榜']),
      cover: IMG.restaurants.food1,  // reusing food1 image
      images: JSON.stringify([IMG.restaurants.food1, IMG.restaurants.food1, IMG.restaurants.food1]),
      features: JSON.stringify(['包厢', '支持刷卡', '支持外卖', '有团购', '可承办宴席']),
      status: 'active',
      sort: 4
    }
  ];

  for (const r of restaurants) {
    await conn.execute(
      `INSERT INTO restaurants (name, cuisine, location, latitude, longitude, rating, reviews, price, open_time,
       description, tags, cover, features, images, status, sort, create_time, update_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [r.name, r.cuisine, r.location, r.latitude, r.longitude, r.rating, r.reviews, r.price, r.open_time,
       r.description, r.tags, r.cover, r.features, r.images, r.status, r.sort, t, t]
    );
  }
  console.log(`  ✅ Inserted ${restaurants.length} restaurants`);

  // =====================================================
  // 6. BANNERS (3 records)
  // =====================================================
  console.log('\n🖼️  Inserting banners...');
  await conn.execute('DELETE FROM banners');

  const banners = [
    { title: '热门景点推荐', image: IMG.banners.banner1, link_type: 'attraction', link_value: '1', sort: 1, status: 1 },
    { title: '精选酒店优惠', image: IMG.banners.banner2, link_type: 'hotel', link_value: '1', sort: 2, status: 1 },
    { title: '特色美食推荐', image: IMG.banners.banner3, link_type: 'restaurant', link_value: '1', sort: 3, status: 1 }
  ];

  for (const b of banners) {
    await conn.execute(
      `INSERT INTO banners (title, image, link_type, link_value, sort, status, create_time, update_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [b.title, b.image, b.link_type, b.link_value, b.sort, b.status, t, t]
    );
  }
  console.log(`  ✅ Inserted ${banners.length} banners`);

  // =====================================================
  // 7. HOT ATTRACTIONS / HOTELS / RESTAURANTS
  // =====================================================
  console.log('\n🔥 Inserting hot items...');

  // Clear existing
  await conn.execute('DELETE FROM hot_attractions');
  await conn.execute('DELETE FROM hot_hotels');
  await conn.execute('DELETE FROM hot_restaurants');

  for (let i = 1; i <= 5; i++) {
    await conn.execute(`INSERT INTO hot_attractions (item_id, sort, create_time) VALUES (?, ?, ?)`, [i, i, t]);
  }
  for (let i = 1; i <= 4; i++) {
    await conn.execute(`INSERT INTO hot_hotels (item_id, sort, create_time) VALUES (?, ?, ?)`, [i, i, t]);
  }
  for (let i = 1; i <= 4; i++) {
    await conn.execute(`INSERT INTO hot_restaurants (item_id, sort, create_time) VALUES (?, ?, ?)`, [i, i, t]);
  }
  console.log('  ✅ Hot items inserted');

  // =====================================================
  // Summary
  // =====================================================
  console.log('\n========================================');
  console.log('📊 Database Statistics:');
  const [a] = await conn.execute('SELECT COUNT(*) as c FROM attractions');
  const [tt] = await conn.execute('SELECT COUNT(*) as c FROM ticket_types');
  const [h] = await conn.execute('SELECT COUNT(*) as c FROM hotels');
  const [rt] = await conn.execute('SELECT COUNT(*) as c FROM room_types');
  const [r] = await conn.execute('SELECT COUNT(*) as c FROM restaurants');
  const [b] = await conn.execute('SELECT COUNT(*) as c FROM banners');
  const [ha] = await conn.execute('SELECT COUNT(*) as c FROM hot_attractions');
  const [hh] = await conn.execute('SELECT COUNT(*) as c FROM hot_hotels');
  const [hr] = await conn.execute('SELECT COUNT(*) as c FROM hot_restaurants');
  console.log(`   景点 (attractions):        ${a[0].c} 条`);
  console.log(`   票种 (ticket_types):       ${tt[0].c} 条`);
  console.log(`   酒店 (hotels):             ${h[0].c} 条`);
  console.log(`   房型 (room_types):         ${rt[0].c} 条`);
  console.log(`   餐厅 (restaurants):        ${r[0].c} 条`);
  console.log(`   轮播图 (banners):          ${b[0].c} 条`);
  console.log(`   热门景点:                   ${ha[0].c} 条`);
  console.log(`   热门酒店:                   ${hh[0].c} 条`);
  console.log(`   热门餐厅:                   ${hr[0].c} 条`);
  console.log('========================================');
  console.log('✅ 所有测试数据导入完成！');

  await conn.end();
}

seed().catch(err => {
  console.error('❌ Error:', err.message);
  process.exit(1);
});
