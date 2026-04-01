/**
 * Mock 模拟数据
 */

// Banner 数据
const banners = [
  {
    id: 1,
    imageUrl: 'https://picsum.photos/750/440?random=1',
    title: '云南旅游季',
    subtitle: '彩云之南，四季如春'
  },
  {
    id: 2,
    imageUrl: 'https://picsum.photos/750/440?random=2',
    title: '大理古城',
    subtitle: '风花雪月，自在大理'
  },
  {
    id: 3,
    imageUrl: 'https://picsum.photos/750/440?random=3',
    title: '丽江古城',
    subtitle: '艳遇之城，邂逅丽江'
  },
  {
    id: 4,
    imageUrl: 'https://picsum.photos/750/440?random=4',
    title: '香格里拉',
    subtitle: '心中的日月'
  },
  {
    id: 5,
    imageUrl: 'https://picsum.photos/750/440?random=5',
    title: '西双版纳',
    subtitle: '热带雨林，奇珍异兽'
  }
]

// 景点列表（独立列表）
const attractionsList = [
  {
    id: 1,
    name: '大理古城',
    imageUrl: 'https://picsum.photos/400/267?random=10',
    rating: 4.8,
    reviewCount: 10234,
    price: 120,
    location: '云南省大理白族自治州大理市',
    tags: ['5A景区', '世界遗产']
  },
  {
    id: 2,
    name: '丽江古城',
    imageUrl: 'https://picsum.photos/400/267?random=11',
    rating: 4.9,
    reviewCount: 20567,
    price: 80,
    location: '云南省丽江市古城区',
    tags: ['5A景区', '古镇']
  },
  {
    id: 3,
    name: '玉龙雪山',
    imageUrl: 'https://picsum.photos/400/267?random=12',
    rating: 4.7,
    reviewCount: 8934,
    price: 280,
    location: '云南省丽江市玉龙纳西族自治县',
    tags: ['5A景区', '雪山']
  },
  {
    id: 4,
    name: '洱海',
    imageUrl: 'https://picsum.photos/400/267?random=13',
    rating: 4.6,
    reviewCount: 6543,
    price: 0,
    location: '云南省大理白族自治州',
    tags: ['4A景区', '湖泊']
  },
  {
    id: 5,
    name: '香格里拉普达措',
    imageUrl: 'https://picsum.photos/400/267?random=14',
    rating: 4.8,
    reviewCount: 4321,
    price: 180,
    location: '云南省迪庆藏族自治州香格里拉市',
    tags: ['5A景区', '国家公园']
  },
  {
    id: 6,
    name: '石林风景区',
    imageUrl: 'https://picsum.photos/400/267?random=15',
    rating: 4.7,
    reviewCount: 7654,
    price: 130,
    location: '云南省昆明市石林彝族自治县',
    tags: ['5A景区', '世界遗产']
  },
  {
    id: 7,
    name: '西双版纳热带雨林',
    imageUrl: 'https://picsum.photos/400/267?random=16',
    rating: 4.6,
    reviewCount: 5432,
    price: 150,
    location: '云南省西双版纳傣族自治州',
    tags: ['5A景区', '热带雨林']
  },
  {
    id: 8,
    name: '腾冲热海风景区',
    imageUrl: 'https://picsum.photos/400/267?random=17',
    rating: 4.5,
    reviewCount: 3210,
    price: 78,
    location: '云南省保山市腾冲市',
    tags: ['4A景区', '地热温泉']
  },
  {
    id: 9,
    name: '普者黑风景区',
    imageUrl: 'https://picsum.photos/400/267?random=18',
    rating: 4.7,
    reviewCount: 4123,
    price: 130,
    location: '云南省文山壮族苗族自治州丘北县',
    tags: ['4A景区', '喀斯特']
  },
  {
    id: 10,
    name: '泸沽湖',
    imageUrl: 'https://picsum.photos/400/267?random=19',
    rating: 4.9,
    reviewCount: 6789,
    price: 70,
    location: '云南省丽江市宁蒗彝族自治县',
    tags: ['4A景区', '高原湖泊']
  }
]

// 热门景点
const hotAttractions = [
  {
    id: 1,
    name: '大理古城',
    imageUrl: 'https://picsum.photos/400/267?random=10',
    rating: 4.8,
    reviewCount: 10234,
    price: 120,
    location: '云南省大理白族自治州大理市',
    tags: ['5A景区', '世界遗产']
  },
  {
    id: 2,
    name: '丽江古城',
    imageUrl: 'https://picsum.photos/400/267?random=11',
    rating: 4.9,
    reviewCount: 20567,
    price: 80,
    location: '云南省丽江市古城区',
    tags: ['5A景区', '古镇']
  },
  {
    id: 3,
    name: '玉龙雪山',
    imageUrl: 'https://picsum.photos/400/267?random=12',
    rating: 4.7,
    reviewCount: 8934,
    price: 280,
    location: '云南省丽江市玉龙纳西族自治县',
    tags: ['5A景区', '雪山']
  },
  {
    id: 4,
    name: '洱海',
    imageUrl: 'https://picsum.photos/400/267?random=13',
    rating: 4.6,
    reviewCount: 6543,
    price: 0,
    location: '云南省大理白族自治州',
    tags: ['4A景区', '湖泊']
  },
  {
    id: 5,
    name: '香格里拉普达措',
    imageUrl: 'https://picsum.photos/400/267?random=14',
    rating: 4.8,
    reviewCount: 4321,
    price: 180,
    location: '云南省迪庆藏族自治州香格里拉市',
    tags: ['5A景区', '国家公园']
  },
  {
    id: 6,
    name: '石林风景区',
    imageUrl: 'https://picsum.photos/400/267?random=15',
    rating: 4.7,
    reviewCount: 7654,
    price: 130,
    location: '云南省昆明市石林彝族自治县',
    tags: ['5A景区', '世界遗产']
  }
]

// 季节推荐
const seasonalRecommend = [
  {
    id: 1,
    name: '罗平油菜花',
    imageUrl: 'https://picsum.photos/280/320?random=20',
    tag: '赏花季',
    desc: '2-3月限定'
  },
  {
    id: 2,
    name: '腾冲热海温泉',
    imageUrl: 'https://picsum.photos/280/320?random=21',
    tag: '温泉季',
    desc: '秋冬必泡'
  },
  {
    id: 3,
    name: '轿子雪山滑雪',
    imageUrl: 'https://picsum.photos/280/320?random=22',
    tag: '滑雪季',
    desc: '冬季限定'
  },
  {
    id: 4,
    name: '普者黑荷花',
    imageUrl: 'https://picsum.photos/280/320?random=23',
    tag: '赏荷季',
    desc: '6-8月限定'
  },
  {
    id: 5,
    name: '东川红土地',
    imageUrl: 'https://picsum.photos/280/320?random=24',
    tag: '摄影季',
    desc: '最佳拍摄期'
  }
]

// 景点详情
const getAttractionDetail = (id) => {
  const base = hotAttractions.find(a => a.id === id) || hotAttractions[0]
  return {
    ...base,
    description: '大理古城位于云南省大理白族自治州大理市，是中国首批24个历史文化名城之一。古城内有多处文物古迹，如五华楼、天主教堂、人民路等。街道两侧是古色古香的民居，青石板路、白墙黛瓦，处处体现着白族传统建筑的魅力。夜幕降临，华灯初上，古城更显浪漫与神秘。',
    openTime: '08:00-18:00',
    tips: ['建议游玩3-4小时', '建议提前预订门票', '注意防晒'],
    images: [
      'https://picsum.photos/750/500?random=30',
      'https://picsum.photos/750/500?random=31',
      'https://picsum.photos/750/500?random=32',
      'https://picsum.photos/750/500?random=33',
      'https://picsum.photos/750/500?random=34'
    ],
    reviews: [
      {
        id: 1,
        userName: '旅行者小王',
        avatar: 'https://picsum.photos/80/80?random=40',
        rating: 5,
        content: '风景非常美！古城的建筑很有特色，夜晚的灯火特别浪漫。白族的扎染和银饰也很值得购买。',
        images: ['https://picsum.photos/200/200?random=41', 'https://picsum.photos/200/200?random=42'],
        date: '2024-01-15',
        likeCount: 234
      },
      {
        id: 2,
        userName: '摄影爱好者',
        avatar: 'https://picsum.photos/80/80?random=43',
        rating: 4,
        content: '拍照很出片，但是人有点多。建议早上早点去，能拍到很干净的画面。',
        images: ['https://picsum.photos/200/200?random=44'],
        date: '2024-01-10',
        likeCount: 123
      }
    ]
  }
}

// 票种（16种）
const ticketTypes = [
  { id: 1, name: '成人票', price: 120, stock: 999, desc: '适用于18-60岁成人' },
  { id: 2, name: '优待票', price: 60, stock: 100, desc: '学生、老人凭证入园' },
  { id: 3, name: '儿童票', price: 0, stock: 200, desc: '身高1.2米以下儿童免费' },
  { id: 4, name: '老人票', price: 60, stock: 50, desc: '65岁以上老人凭证入园' },
  { id: 5, name: '学生票', price: 60, stock: 80, desc: '全日制大中小学生凭证' },
  { id: 6, name: '军人票', price: 60, stock: 20, desc: '现役/退役军人凭证入园' },
  { id: 7, name: '医护人员票', price: 60, stock: 30, desc: '医务工作者凭证入园' },
  { id: 8, name: '亲子票（1大1小）', price: 150, stock: 50, desc: '1名成人+1名身高1.2-1.5米儿童' },
  { id: 9, name: '家庭票（2大1小）', price: 280, stock: 30, desc: '2名成人+1名身高1.2-1.5米儿童' },
  { id: 10, name: '情侣票（2人）', price: 200, stock: 40, desc: '含两张成人票，赠送合影券' },
  { id: 11, name: '团队票（10人起）', price: 90, stock: 200, desc: '10人及以上团队，需提前预约' },
  { id: 12, name: '夜场票', price: 80, stock: 100, desc: '限指定日期16:00后入园' },
  { id: 13, name: '年卡', price: 399, stock: 50, desc: '一年内无限次入园' },
  { id: 14, name: 'VIP专属票', price: 299, stock: 20, desc: '免排队，专属通道，赠专属礼品' },
  { id: 15, name: '摄影票', price: 200, stock: 15, desc: '含专业摄影陪同服务' },
  { id: 16, name: '套票（含观光车）', price: 180, stock: 60, desc: '成人票+景区内观光车' }
]

// 酒店列表
const hotels = [
  {
    id: 1,
    name: '大理古城希尔顿酒店',
    imageUrl: 'https://picsum.photos/400/300?random=50',
    images: [
      'https://picsum.photos/750/500?random=501',
      'https://picsum.photos/750/500?random=502',
      'https://picsum.photos/750/500?random=503',
      'https://picsum.photos/750/500?random=504',
      'https://picsum.photos/750/500?random=505'
    ],
    rating: 4.8,
    reviewCount: 2345,
    price: 580,
    star: 5,
    location: '大理古城内',
    tags: ['豪华酒店', '古城C位'],
    facilities: ['免费WiFi', '停车场', '游泳池', '餐厅']
  },
  {
    id: 2,
    name: '丽江铂尔曼度假酒店',
    imageUrl: 'https://picsum.photos/400/300?random=51',
    images: [
      'https://picsum.photos/750/500?random=511',
      'https://picsum.photos/750/500?random=512',
      'https://picsum.photos/750/500?random=513',
      'https://picsum.photos/750/500?random=514',
      'https://picsum.photos/750/500?random=515'
    ],
    rating: 4.7,
    reviewCount: 1890,
    price: 450,
    star: 5,
    location: '丽江古城区',
    tags: ['度假酒店', '雪山景观'],
    facilities: ['免费WiFi', '健身房', 'SPA', '餐厅']
  },
  {
    id: 3,
    name: '昆明佳华广场酒店',
    imageUrl: 'https://picsum.photos/400/300?random=52',
    images: [
      'https://picsum.photos/750/500?random=521',
      'https://picsum.photos/750/500?random=522',
      'https://picsum.photos/750/500?random=523',
      'https://picsum.photos/750/500?random=524',
      'https://picsum.photos/750/500?random=525'
    ],
    rating: 4.6,
    reviewCount: 3210,
    price: 320,
    star: 5,
    location: '昆明市中心',
    tags: ['商务酒店', '地铁直达'],
    facilities: ['免费WiFi', '健身房', '会议室', '餐厅']
  },
  {
    id: 4,
    name: '香格里拉松赞绿谷酒店',
    imageUrl: 'https://picsum.photos/400/300?random=53',
    images: [
      'https://picsum.photos/750/500?random=531',
      'https://picsum.photos/750/500?random=532',
      'https://picsum.photos/750/500?random=533',
      'https://picsum.photos/750/500?random=534',
      'https://picsum.photos/750/500?random=535'
    ],
    rating: 4.9,
    reviewCount: 876,
    price: 680,
    star: 5,
    location: '香格里拉市区',
    tags: ['精品酒店', '藏式风格'],
    facilities: ['免费WiFi', '停车场', '管家服务', '特色餐厅']
  },
  {
    id: 5,
    name: '西双版纳万达文华度假酒店',
    imageUrl: 'https://picsum.photos/400/300?random=54',
    images: [
      'https://picsum.photos/750/500?random=541',
      'https://picsum.photos/750/500?random=542',
      'https://picsum.photos/750/500?random=543',
      'https://picsum.photos/750/500?random=544',
      'https://picsum.photos/750/500?random=545'
    ],
    rating: 4.7,
    reviewCount: 1567,
    price: 520,
    star: 5,
    location: '西双版纳度假区',
    tags: ['度假酒店', '雨林风光'],
    facilities: ['免费WiFi', '游泳池', '儿童乐园', '泰式餐厅']
  },
  {
    id: 6,
    name: '楚雄云华宾馆',
    imageUrl: 'https://picsum.photos/400/300?random=55',
    images: [
      'https://picsum.photos/750/500?random=551',
      'https://picsum.photos/750/500?random=552',
      'https://picsum.photos/750/500?random=553',
      'https://picsum.photos/750/500?random=554',
      'https://picsum.photos/750/500?random=555'
    ],
    rating: 4.4,
    reviewCount: 543,
    price: 180,
    star: 4,
    location: '楚雄市区',
    tags: ['经济舒适', '性价比高'],
    facilities: ['免费WiFi', '停车场', '餐厅']
  }
]

// 餐厅分类
const restaurantCategories = [
  { id: 0, name: '全部' },
  { id: 1, name: '云南菜' },
  { id: 2, name: '火锅' },
  { id: 3, name: '烧烤' },
  { id: 4, name: '小吃快餐' },
  { id: 5, name: '特色餐厅' },
  { id: 6, name: '咖啡厅' }
]

// 餐厅列表
const restaurants = [
  {
    id: 1,
    name: '大理段氏私房菜',
    imageUrl: 'https://picsum.photos/400/300?random=60',
    images: [
      'https://picsum.photos/750/500?random=601',
      'https://picsum.photos/750/500?random=602',
      'https://picsum.photos/750/500?random=603',
      'https://picsum.photos/750/500?random=604',
      'https://picsum.photos/750/500?random=605'
    ],
    rating: 4.8,
    reviewCount: 1234,
    price: 88,
    categoryId: 1,
    location: '大理古城内',
    tags: ['云南菜', '私房菜'],
    recommended: '过桥米线、汽锅鸡'
  },
  {
    id: 2,
    name: '丽江腊排骨火锅',
    imageUrl: 'https://picsum.photos/400/300?random=61',
    images: [
      'https://picsum.photos/750/500?random=611',
      'https://picsum.photos/750/500?random=612',
      'https://picsum.photos/750/500?random=613',
      'https://picsum.photos/750/500?random=614',
      'https://picsum.photos/750/500?random=615'
    ],
    rating: 4.7,
    reviewCount: 2345,
    price: 68,
    categoryId: 2,
    location: '丽江古城区',
    tags: ['火锅', '当地特色'],
    recommended: '腊排骨、腊肉火锅'
  },
  {
    id: 3,
    name: '昆明老滇味',
    imageUrl: 'https://picsum.photos/400/300?random=62',
    images: [
      'https://picsum.photos/750/500?random=621',
      'https://picsum.photos/750/500?random=622',
      'https://picsum.photos/750/500?random=623',
      'https://picsum.photos/750/500?random=624',
      'https://picsum.photos/750/500?random=625'
    ],
    rating: 4.6,
    reviewCount: 987,
    price: 55,
    categoryId: 1,
    location: '昆明市中心',
    tags: ['云南菜', '老字号'],
    recommended: '过桥米线、破酥包'
  },
  {
    id: 4,
    name: '版纳傣家乐',
    imageUrl: 'https://picsum.photos/400/300?random=63',
    images: [
      'https://picsum.photos/750/500?random=631',
      'https://picsum.photos/750/500?random=632',
      'https://picsum.photos/750/500?random=633',
      'https://picsum.photos/750/500?random=634',
      'https://picsum.photos/750/500?random=635'
    ],
    rating: 4.9,
    reviewCount: 765,
    price: 75,
    categoryId: 5,
    location: '西双版纳',
    tags: ['傣族菜', '特色餐厅'],
    recommended: '傣族手抓饭、香茅草烤鱼'
  },
  {
    id: 5,
    name: '香格里拉藏家乐',
    imageUrl: 'https://picsum.photos/400/300?random=64',
    images: [
      'https://picsum.photos/750/500?random=641',
      'https://picsum.photos/750/500?random=642',
      'https://picsum.photos/750/500?random=643',
      'https://picsum.photos/750/500?random=644',
      'https://picsum.photos/750/500?random=645'
    ],
    rating: 4.7,
    reviewCount: 654,
    price: 80,
    categoryId: 5,
    location: '香格里拉',
    tags: ['藏餐', '特色餐厅'],
    recommended: '牦牛肉火锅、酥油茶'
  },
  {
    id: 6,
    name: '昆明过桥米线旗舰店',
    imageUrl: 'https://picsum.photos/400/300?random=65',
    images: [
      'https://picsum.photos/750/500?random=651',
      'https://picsum.photos/750/500?random=652',
      'https://picsum.photos/750/500?random=653',
      'https://picsum.photos/750/500?random=654',
      'https://picsum.photos/750/500?random=655'
    ],
    rating: 4.5,
    reviewCount: 3456,
    price: 45,
    categoryId: 1,
    location: '昆明市中心',
    tags: ['云南菜', '米线'],
    recommended: '过桥米线套餐'
  }
]

// 用户信息
const userInfo = {
  id: 1,
  nickName: '旅行爱好者',
  avatar: 'https://picsum.photos/120/120?random=70',
  phone: '138****5678',
  level: '旅行达人',
  levelIcon: '⭐',
  stats: {
    footprint: 12,
    favorites: 48,
    reviews: 23,
    notes: 5
  }
}

// 收藏
const favorites = [
  { id: 1, itemId: 11, type: 'attraction', name: '大理古城', cover: 'https://picsum.photos/400/300?random=10', rating: 4.8, location: '云南大理', price: 0 },
  { id: 2, itemId: 12, type: 'attraction', name: '丽江古城', cover: 'https://picsum.photos/400/300?random=11', rating: 4.7, location: '云南丽江', price: 0 },
  { id: 3, itemId: 9, type: 'hotel', name: '北京王府半岛酒店', cover: 'https://picsum.photos/400/300?random=50', rating: 4.9, location: '北京东城区', price: 2580 },
  { id: 4, itemId: 10, type: 'hotel', name: '北京国际饭店', cover: 'https://picsum.photos/400/300?random=51', rating: 4.8, location: '北京东城区', price: 980 },
  { id: 5, itemId: 9, type: 'restaurant', name: '全聚德烤鸭店（前门店）', cover: 'https://picsum.photos/400/300?random=60', rating: 4.6, location: '北京东城区', price: 198 }
]

// 优惠券
const coupons = [
  { id: 1, name: '景区门票满100减10', condition: '满100元', amount: 10, discount: 10, expireDate: '2026-12-31' },
  { id: 2, name: '酒店预订满300减30', condition: '满300元', amount: 30, discount: 30, expireDate: '2026-12-31' },
  { id: 3, name: '餐饮消费满50减5', condition: '满50元', amount: 5, discount: 5, expireDate: '2026-12-31' },
  { id: 4, name: '新用户专享券', condition: '无门槛', amount: 20, discount: 20, expireDate: '2026-12-31', type: '新人专享' }
]

// 订单（格式与真实API保持一致）
const orders = [
  {
    id: 1,
    order_no: 'ORD20260327001',
    type: 'ticket',
    item_id: 11,
    item_name: '大理古城',
    item_image: 'https://picsum.photos/400/267?random=10',
    ticket_type_name: '成人票',
    unit_price: 120,
    quantity: 2,
    total_price: 240,
    actual_price: 240,
    visit_date: '2026-04-05',
    contact_name: '张三',
    contact_phone: '181****2608',
    verify_code: 'ALP20240101',
    status: 'paid',  // 待出行
    pay_time: '2026-03-27T10:00:00.000Z',
    create_time: '2026-03-27T09:30:00.000Z'
  },
  {
    id: 2,
    order_no: 'ORD20260327002',
    type: 'hotel',
    item_id: 9,
    item_name: '北京王府半岛酒店',
    item_image: 'https://picsum.photos/400/300?random=50',
    room_type_name: '豪华大床房',
    unit_price: 2580,
    quantity: 1,
    total_price: 2580,
    actual_price: 2580,
    visit_date: null,
    check_in_date: '2026-04-10',
    check_out_date: '2026-04-12',
    contact_name: '张三',
    contact_phone: '181****2608',
    verify_code: 'ALP20240102',
    status: 'paid',
    pay_time: '2026-03-27T11:00:00.000Z',
    create_time: '2026-03-27T10:30:00.000Z'
  },
  {
    id: 3,
    order_no: 'ORD20260328001',
    type: 'ticket',
    item_id: 12,
    item_name: '八达岭长城',
    item_image: 'https://picsum.photos/400/267?random=11',
    ticket_type_name: '成人票',
    unit_price: 40,
    quantity: 3,
    total_price: 120,
    actual_price: 120,
    visit_date: '2026-04-08',
    contact_name: '李四',
    contact_phone: '138****1234',
    verify_code: '',
    status: 'pending',  // 待支付
    pay_time: null,
    create_time: '2026-03-28T09:00:00.000Z'
  },
  {
    id: 4,
    order_no: 'ORD20260325001',
    type: 'restaurant',
    item_id: 9,
    item_name: '全聚德烤鸭店（前门店）',
    item_image: 'https://picsum.photos/400/300?random=60',
    unit_price: 198,
    quantity: 2,
    total_price: 396,
    actual_price: 396,
    visit_date: '2026-03-25',
    contact_name: '王五',
    contact_phone: '139****5678',
    verify_code: 'ALP20232501',
    status: 'used',  // 已完成
    pay_time: '2026-03-25T12:30:00.000Z',
    create_time: '2026-03-25T12:00:00.000Z'
  }
]

// 酒店房型（9种）
const hotelRooms = [
  {
    id: 1,
    hotelId: 1,
    name: '豪华大床房',
    price: 580,
    stock: 10,
    bedType: '1.8米大床',
    area: '35㎡',
    floor: '6-10层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '冰箱', '城市景观']
  },
  {
    id: 2,
    hotelId: 1,
    name: '豪华双床房',
    price: 620,
    stock: 8,
    bedType: '1.2米单人床×2',
    area: '38㎡',
    floor: '6-10层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '冰箱', '城市景观']
  },
  {
    id: 3,
    hotelId: 1,
    name: '古城景观套房',
    price: 880,
    stock: 4,
    bedType: '1.8米大床',
    area: '55㎡',
    floor: '8-10层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '冰箱', '古城景观', '阳台', '浴缸']
  },
  {
    id: 4,
    hotelId: 2,
    name: '雪山景观大床房',
    price: 520,
    stock: 6,
    bedType: '1.8米大床',
    area: '32㎡',
    floor: '3-5层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '雪山景观', '阳台']
  },
  {
    id: 5,
    hotelId: 2,
    name: '家庭亲子房',
    price: 680,
    stock: 5,
    bedType: '1.8米大床+1.2米单人床',
    area: '48㎡',
    floor: '4-6层',
    maxOccupancy: 3,
    facilities: ['免费WiFi', '独立卫浴', '空调', '冰箱', '儿童用品', '阳台']
  },
  {
    id: 6,
    hotelId: 2,
    name: '花园景观套房',
    price: 750,
    stock: 3,
    bedType: '1.8米大床',
    area: '60㎡',
    floor: '1-2层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '花园景观', '阳台', '浴缸', '管家服务']
  },
  {
    id: 7,
    hotelId: 3,
    name: '商务标准间',
    price: 380,
    stock: 15,
    bedType: '1.2米单人床×2',
    area: '28㎡',
    floor: '5-12层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '高速网络', '办公桌']
  },
  {
    id: 8,
    hotelId: 3,
    name: '行政大床房',
    price: 480,
    stock: 8,
    bedType: '1.8米大床',
    area: '35㎡',
    floor: '12-15层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '高速网络', '行政礼遇', '欢迎水果']
  },
  {
    id: 9,
    hotelId: 3,
    name: '总统套房',
    price: 1288,
    stock: 1,
    bedType: '2米大床',
    area: '120㎡',
    floor: '18层',
    maxOccupancy: 2,
    facilities: ['免费WiFi', '独立卫浴', '空调', '高速网络', '客厅', '餐厅', '浴缸', '专属管家', '机场接送']
  }
]

// 创建订单
const createOrder = (data) => {
  return {
    id: Date.now(),
    order_no: 'ORD' + Date.now(),
    type: data.type || 'ticket',
    item_id: data.itemId || data.item_id,
    item_name: data.itemName || data.item_name || '',
    item_image: data.itemImage || data.item_image || '',
    ticket_type_name: data.ticketTypeName || data.ticket_type_name || '成人票',
    unit_price: data.unitPrice || data.unit_price || 0,
    quantity: data.quantity || 1,
    total_price: data.totalPrice || data.total_price || 0,
    actual_price: data.actualPrice || data.actual_price || 0,
    visit_date: data.visitDate || data.visit_date || '',
    check_in_date: data.checkInDate || data.check_in_date || '',
    check_out_date: data.checkOutDate || data.check_out_date || '',
    contact_name: data.contactName || data.contact_name || '',
    contact_phone: data.contactPhone || data.contact_phone || '',
    verify_code: 'VC' + Date.now(),
    status: 'pending'
  }
}

// 订单详情
const getOrderDetail = (id) => {
  // 支持字符串ID和数字ID
  const idNum = typeof id === 'string' ? parseInt(id) : id
  const base = orders.find(o => o.id === idNum || o.id === id) || orders[0]
  
  // type: 'ticket' = 景点, 'hotel' = 酒店, 'restaurant' = 餐饮
  const orderType = base.type || 'ticket'
  const verifyCode = base.verify_code || base.verifyCode || ('VC' + Date.now())

  if (orderType === 'hotel') {
    const hotel = hotels.find(h => h.id === base.item_id) || hotels[0]
    return {
      ...base,
      type: 'hotel',
      verify_code: verifyCode,
      hotelName: hotel.name,
      hotelImage: hotel.imageUrl,
      checkInDate: base.check_in_date || '2026-04-01',
      checkOutDate: base.check_out_date || '2026-04-02',
      guestName: base.contact_name || '张三',
      guestPhone: base.contact_phone || '138****5678',
      roomType: base.room_type_name || '标准房',
      facilities: ['免费WiFi', '停车场', '游泳池'],
      policy: '入住时间14:00后，退房时间12:00前。提前入住或延迟退房需视房态而定。'
    }
  }

  if (orderType === 'restaurant') {
    const restaurant = restaurants.find(r => r.id === base.item_id) || restaurants[0]
    return {
      ...base,
      type: 'restaurant',
      verify_code: verifyCode,
      restaurantName: restaurant.name,
      restaurantImage: restaurant.imageUrl,
      diningDate: base.visit_date || '2026-04-01',
      diningTime: '12:00',
      guestName: base.contact_name || '张三',
      guestPhone: base.contact_phone || '138****5678',
      tableType: '4人桌',
      dishes: [
        { name: '招牌烤鸭', quantity: 1, price: 198 },
        { name: '配套凉菜', quantity: 1, price: 58 },
        { name: '甜点', quantity: 1, price: 38 }
      ]
    }
  }

  // 默认：景点门票
  const ticket = ticketTypes.find(t => t.name === (base.ticket_type_name || base.ticketType)) || ticketTypes[0]
  return {
    ...base,
    type: 'ticket',
    verify_code: verifyCode,
    attractionDetail: getAttractionDetail(base.item_id || 1),
    ticketInfo: ticket,
    qrCode: 'https://picsum.photos/200/200?random=' + (id || Date.now()),
    validDate: base.visit_date || base.date,
    usageTime: null,
    guestName: base.contact_name || '张三',
    guestPhone: base.contact_phone || '138****5678',
    idCard: '530***********1234',
    policy: '入园时请出示订单二维码，有效期内任意一天使用。门票售出后不支持退换。'
  }
}

// 首页数据整合
const homeData = {
  banners,
  hotAttractions,
  hotHotels: hotels.slice(0, 4),  // 取前4个热门酒店
  hotRestaurants: restaurants.slice(0, 4),  // 取前4个热门餐厅
  seasonalRecommend
}

// 酒店详情
const getHotelDetail = (id) => {
  const hotel = hotels.find(h => h.id === id) || hotels[0]
  const rooms = hotelRooms.filter(r => r.hotelId === id)
  return {
    ...hotel,
    images: hotel.images || [
      'https://picsum.photos/750/500?random=100',
      'https://picsum.photos/750/500?random=101',
      'https://picsum.photos/750/500?random=102',
      'https://picsum.photos/750/500?random=103',
      'https://picsum.photos/750/500?random=104'
    ],
    description: `${hotel.name}位于${hotel.location}，是您商务出行和家庭旅游的理想选择。酒店设施完善，服务周到，欢迎您的光临。`,
    facilities: hotel.facilities || ['免费WiFi', '停车场', '游泳池', '健身房', '餐厅'],
    rooms
  }
}

// 餐厅详情
const getRestaurantDetail = (id) => {
  const restaurant = restaurants.find(r => r.id === id) || restaurants[0]
  return {
    ...restaurant,
    images: restaurant.images || [
      'https://picsum.photos/750/500?random=200',
      'https://picsum.photos/750/500?random=201',
      'https://picsum.photos/750/500?random=202',
      'https://picsum.photos/750/500?random=203',
      'https://picsum.photos/750/500?random=204'
    ],
    description: `${restaurant.name}是一家以特色美食著称的餐厅，位于${restaurant.location}。餐厅环境优雅，菜品丰富多样，欢迎广大食客光临。`,
    openTime: '09:00-22:00',
    features: ['免费WiFi', '包厢', '停车位', '外卖服务']
  }
}

// 为 attractionsList 添加 images 数组
attractionsList.forEach((item, index) => {
  item.images = [
    `https://picsum.photos/750/500?random=${30 + index}`,
    `https://picsum.photos/750/500?random=${31 + index}`,
    `https://picsum.photos/750/500?random=${32 + index}`,
    `https://picsum.photos/750/500?random=${33 + index}`,
    `https://picsum.photos/750/500?random=${34 + index}`
  ]
})

module.exports = {
  banners,
  homeData,
  attractionsList,
  hotAttractions,
  seasonalRecommend,
  getAttractionDetail,
  ticketTypes,
  hotels,
  hotelRooms,
  getHotelDetail,
  restaurantCategories,
  restaurants,
  getRestaurantDetail,
  userInfo,
  coupons,
  favorites,
  orders,
  createOrder,
  getOrderDetail
}
