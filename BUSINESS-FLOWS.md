# 智慧旅游项目 - 业务模块流程图与模拟数据

> 最后更新: 2026-03-27

---

## 一、业务模块总览

```
┌─────────────────────────────────────────────────────────────────┐
│                          首页 (index)                            │
│    ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐         │
│    │ 🏛️景点  │  │ 🏨酒店  │  │ 🍜餐饮  │  │ 🎫门票  │         │
│    └────┬────┘  └────┬────┘  └────┬────┘  └────┬────┘         │
└─────────┼────────────┼────────────┼────────────┼───────────────┘
          │            │            │            │
          ▼            ▼            ▼            ▼
    ┌───────────┐ ┌─────────┐ ┌───────────┐ ┌─────────┐
    │ 景点列表  │ │ 酒店列表 │ │ 餐厅列表  │ │ 票种列表 │
    │  (list)  │ │  (list)  │ │  (list)   │ │ (tickets)│
    └─────┬─────┘ └────┬────┘ └─────┬─────┘ └────┬────┘
          │            │            │            │
          ▼            ▼            ▼            ▼
    ┌───────────┐ ┌─────────┐ ┌───────────┐ ┌─────────┐
    │ 景点详情  │ │ 酒店详情 │ │ 餐厅详情  │ │ 预订确认 │
    │(detail)  │ │(detail)  │ │ (detail)  │ │ (book)  │
    └─────┬─────┘ └────┬────┘ └─────┬─────┘ └────┬────┘
          │            │            │            │
          └────────────┴────────────┴────────────┘
                           │
                           ▼
                    ┌─────────────┐
                    │  创建订单    │
                    │  (checkout) │
                    └──────┬──────┘
                           │
          ┌────────────────┼────────────────┐
          │                │                │
          ▼                ▼                ▼
    ┌──────────┐    ┌──────────┐    ┌──────────┐
    │ 支付成功  │    │ 待支付    │    │ 支付失败  │
    └────┬─────┘    └────┬─────┘    └──────────┘
         │               │
         ▼               ▼
    ┌──────────┐    ┌──────────┐
    │ 订单列表  │    │ 订单列表  │
    │(我的订单) │    │(待支付)  │
    └────┬─────┘    └──────────┘
         │
         ▼
    ┌──────────┐    ┌──────────┐    ┌──────────┐
    │ 订单详情  │───▶│ 电子票夹  │───▶│ 扫码核销  │
    │(detail)  │    │(wallet)  │    │ (verify) │
    └──────────┘    └──────────┘    └──────────┘
```

---

## 二、首页模块

### 2.1 页面路径
`pages/index/index`

### 2.2 页面结构
```
┌────────────────────────────────┐
│ 🔍 搜索栏                      │
├────────────────────────────────┤
│ ┌────────────────────────────┐ │
│ │     轮播图 (Banners)        │ │
│ │  ┌────┐ ┌────┐ ┌────┐      │ │
│ │  │ 1 │ │ 2 │ │ 3 │      │ │
│ │  └────┘ └────┘ └────┘      │ │
│ └────────────────────────────┘ │
├────────────────────────────────┤
│ 🏛️景点  🏨酒店  🍜餐饮  🎫门票 │
│   [快速入口图标导航]            │
├────────────────────────────────┤
│ 🔥 热门推荐                    │
│ ┌────┐ ┌────┐ ┌────┐          │
│ │景点1│ │景点2│ │景点3│ ...   │
│ └────┘ └────┘ └────┘          │
├────────────────────────────────┤
│ 📍 附近推荐                    │
│ ┌────┐ ┌────┐ ┌────┐          │
│ │酒店1│ │酒店2│ │餐厅1│ ...   │
│ └────┘ └────┘ └────┘          │
└────────────────────────────────┘
```

### 2.3 模拟数据

**轮播图数据 (banners)：**
```json
[
  {
    "id": 1,
    "image": "https://picsum.photos/750/400?random=1",
    "title": "故宫博物院",
    "subtitle": "感受千年历史",
    "linkType": "attraction",
    "linkId": 1
  },
  {
    "id": 2,
    "image": "https://picsum.photos/750/400?random=2",
    "title": "北京王府半岛酒店",
    "subtitle": "奢华体验",
    "linkType": "hotel",
    "linkId": 1
  },
  {
    "id": 3,
    "image": "https://picsum.photos/750/400?random=3",
    "title": "全聚德烤鸭",
    "subtitle": "地道北京味",
    "linkType": "restaurant",
    "linkId": 1
  }
]
```

**热门推荐数据 (hotItems)：**
```json
[
  {
    "id": 1,
    "type": "attraction",
    "itemId": 1,
    "itemName": "故宫博物院",
    "cover": "https://picsum.photos/400/300?random=10",
    "price": 66.00,
    "rating": 4.8,
    "salesCount": 10000
  },
  {
    "id": 2,
    "type": "hotel",
    "itemId": 1,
    "itemName": "北京王府半岛酒店",
    "cover": "https://picsum.photos/400/300?random=11",
    "price": 888.00,
    "rating": 4.9,
    "salesCount": 5000
  }
]
```

---

## 三、景点模块

### 3.1 业务流程
```
┌─────────────┐
│  景点列表   │ ──── 点击景点 ────▶ ┌─────────────┐
│ (attractions)│                    │  景点详情   │
└─────────────┘ ◀──── 返回 ──────── │(attraction-detail)
                                   └──────┬──────┘
                                          │
                                   点击"预订门票"
                                          │
                                          ▼
                                   ┌─────────────┐
                                   │  选择票种   │
                                   │(ticket-types)│
                                   └──────┬──────┘
                                          │
                                   选择数量/日期
                                          │
                                          ▼
                                   ┌─────────────┐
                                   │  订单确认   │
                                   │ (checkout)  │
                                   └─────────────┘
```

### 3.2 景点列表页 (attractions.wxml)
```xml
<view class="attractions-list">
  <!-- 筛选栏 -->
  <view class="filter-bar">
    <text class="filter-item active">全部</text>
    <text class="filter-item">5A景区</text>
    <text class="filter-item">4A景区</text>
    <text class="filter-item">主题乐园</text>
  </view>

  <!-- 景点卡片列表 -->
  <view class="card-list">
    <view class="attraction-card" wx:for="{{attractions}}" wx:key="id">
      <image class="cover" src="{{item.cover}}" mode="aspectFill"/>
      <view class="info">
        <text class="name">{{item.name}}</text>
        <view class="rating">
          <text class="score">⭐ {{item.rating}}</text>
          <text class="reviews"> ({{item.reviewCount}}条评价)</text>
        </view>
        <view class="open-time">🕐 {{item.openTime}}</view>
        <view class="price">
          <text class="amount">¥{{item.price}}</text>
          <text class="unit">起/人</text>
        </view>
      </view>
    </view>
  </view>
</view>
```

### 3.3 模拟数据

**景点列表数据 (attractions)：**
```json
[
  {
    "id": 1,
    "name": "故宫博物院",
    "cover": "https://picsum.photos/400/300?random=10",
    "rating": 4.8,
    "reviewCount": 12580,
    "openTime": "08:30-17:00",
    "price": 66.00,
    "address": "北京市东城区景山前街4号",
    "tags": ["5A景区", "博物馆", "历史"]
  },
  {
    "id": 2,
    "name": "八达岭长城",
    "cover": "https://picsum.photos/400/300?random=11",
    "rating": 4.7,
    "reviewCount": 8960,
    "openTime": "06:30-19:00",
    "price": 45.00,
    "address": "北京市延庆区八达岭镇",
    "tags": ["5A景区", "历史", "户外"]
  },
  {
    "id": 3,
    "name": "颐和园",
    "cover": "https://picsum.photos/400/300?random=12",
    "rating": 4.6,
    "reviewCount": 6500,
    "openTime": "06:30-19:00",
    "price": 30.00,
    "address": "北京市海淀区新建宫门路19号",
    "tags": ["5A景区", "公园", "历史"]
  }
]
```

**景点详情数据 (attractionDetail)：**
```json
{
  "id": 1,
  "name": "故宫博物院",
  "cover": "https://picsum.photos/750/400?random=10",
  "images": [
    "https://picsum.photos/750/400?random=10",
    "https://picsum.photos/750/400?random=15",
    "https://picsum.photos/750/400?random=16"
  ],
  "rating": 4.8,
  "reviewCount": 12580,
  "openTime": "08:30-17:00 (周一闭馆)",
  "address": "北京市东城区景山前街4号",
  "description": "故宫博物院是中国明清两代的皇家宫殿，旧称紫禁城...",
  "features": [
    "世界文化遗产",
    "最大古代宫殿建筑群",
    "珍贵文物186万件"
  ],
  "ticketTypes": [
    {
      "id": 1,
      "name": "成人票",
      "price": 66.00,
      "stock": 1000,
      "description": "成人（60周岁以下）"
    },
    {
      "id": 2,
      "name": "学生票",
      "price": 33.00,
      "stock": 500,
      "description": "大中小学生（不含成人教育）"
    },
    {
      "id": 3,
      "name": "老人票",
      "price": 0.00,
      "stock": 200,
      "description": "60周岁以上老人（凭有效证件）"
    }
  ]
}
```

**票种选择模拟数据 (ticketSelection)：**
```json
{
  "selectedTicket": {
    "id": 1,
    "name": "成人票",
    "price": 66.00
  },
  "quantity": 2,
  "visitDate": "2026-03-28",
  "contactName": "张三",
  "contactPhone": "13800138000",
  "totalPrice": 132.00,
  "couponDiscount": 0,
  "actualPrice": 132.00
}
```

---

## 四、酒店模块

### 4.1 业务流程
```
┌─────────────┐
│  酒店列表   │ ──── 点击酒店 ────▶ ┌─────────────┐
│   (hotels)  │                    │  酒店详情   │
└─────────────┘ ◀──── 返回 ──────── │(hotel-detail)
                                   └──────┬──────┘
                                          │
                                   点击"预订房间"
                                          │
                                          ▼
                                   ┌─────────────┐
                                   │  选择房型   │
                                   │(room-types) │
                                   └──────┬──────┘
                                          │
                                   选择入住/离店日期
                                          │
                                          ▼
                                   ┌─────────────┐
                                   │  订单确认   │
                                   │ (checkout)  │
                                   └─────────────┘
```

### 4.2 模拟数据

**酒店列表数据 (hotels)：**
```json
[
  {
    "id": 1,
    "name": "北京王府半岛酒店",
    "cover": "https://picsum.photos/400/300?random=20",
    "rating": 4.9,
    "reviewCount": 3200,
    "star": 5,
    "address": "北京市东城区金宝街8号",
    "price": 888.00,
    "tags": ["豪华五星级", "王府井", "会议"],
    "facilities": ["WiFi", "停车场", "健身房", "游泳池"]
  },
  {
    "id": 2,
    "name": "北京希尔顿酒店",
    "cover": "https://picsum.photos/400/300?random=21",
    "rating": 4.7,
    "reviewCount": 5600,
    "star": 5,
    "address": "北京市朝阳区东三环北路东方路1号",
    "price": 650.00,
    "tags": ["五星级", "国贸", "商务"],
    "facilities": ["WiFi", "停车场", "健身房"]
  }
]
```

**酒店详情数据 (hotelDetail)：**
```json
{
  "id": 1,
  "name": "北京王府半岛酒店",
  "cover": "https://picsum.photos/750/400?random=20",
  "images": [
    "https://picsum.photos/750/400?random=20",
    "https://picsum.photos/750/400?random=25",
    "https://picsum.photos/750/400?random=26"
  ],
  "rating": 4.9,
  "reviewCount": 3200,
  "star": 5,
  "address": "北京市东城区金宝街8号",
  "phone": "010-85162888",
  "description": "北京王府半岛酒店位于王府井商业区，是北京最豪华的五星级酒店之一...",
  "facilities": [
    {"icon": "📶", "name": "免费WiFi"},
    {"icon": "🅿️", "name": "免费停车"},
    {"icon": "🏊", "name": "游泳池"},
    {"icon": "🏋️", "name": "健身房"},
    {"icon": "🍽️", "name": "餐厅"},
    {"icon": "🛎️", "name": "24小时客房服务"}
  ],
  "roomTypes": [
    {
      "id": 1,
      "name": "豪华大床房",
      "cover": "https://picsum.photos/400/300?random=30",
      "price": 888.00,
      "stock": 10,
      "bedType": "1张1.8米大床",
      "maxGuests": 2,
      "area": "35㎡",
      "floor": "15-18层",
      "window": "有窗"
    },
    {
      "id": 2,
      "name": "行政套房",
      "cover": "https://picsum.photos/400/300?random=31",
      "price": 1588.00,
      "stock": 5,
      "bedType": "1张2米大床",
      "maxGuests": 2,
      "area": "60㎡",
      "floor": "20-25层",
      "window": "有窗"
    }
  ]
}
```

**订房选择模拟数据 (roomBooking)：**
```json
{
  "selectedRoom": {
    "id": 1,
    "name": "豪华大床房",
    "price": 888.00
  },
  "checkInDate": "2026-03-28",
  "checkOutDate": "2026-03-30",
  "nights": 2,
  "quantity": 1,
  "contactName": "李四",
  "contactPhone": "13900139000",
  "subtotal": 1776.00,
  "couponDiscount": 100.00,
  "actualPrice": 1676.00
}
```

---

## 五、餐饮模块

### 5.1 业务流程
```
┌─────────────┐
│  餐厅列表   │ ──── 点击餐厅 ────▶ ┌─────────────┐
│  (dining)   │                    │  餐厅详情   │
└─────────────┘ ◀──── 返回 ──────── │(restaurant-detail)
                                   └──────┬──────┘
                                          │
                                   浏览菜单/预订
                                          │
                                          ▼
                                   ┌─────────────┐
                                   │  订单确认   │
                                   │ (checkout)  │
                                   └─────────────┘
```

### 5.2 模拟数据

**餐厅列表数据 (restaurants)：**
```json
[
  {
    "id": 1,
    "name": "全聚德烤鸭店",
    "cover": "https://picsum.photos/400/300?random=40",
    "rating": 4.6,
    "reviewCount": 4500,
    "cuisineType": "京菜",
    "address": "北京市东城区前门大街30号",
    "price": 150.00,
    "tags": ["老字号", "烤鸭", "必吃榜"],
    "openTime": "10:30-21:30",
    "features": ["景观餐厅", "包厢", "接受预约"]
  },
  {
    "id": 2,
    "name": "东来顺涮肉",
    "cover": "https://picsum.photos/400/300?random=41",
    "rating": 4.5,
    "reviewCount": 3200,
    "cuisineType": "火锅",
    "address": "北京市西城区南锣鼓巷56号",
    "price": 100.00,
    "tags": ["老字号", "涮羊肉", "火锅"],
    "openTime": "11:00-22:00",
    "features": ["露天座位", "包厢"]
  }
]
```

**餐厅详情数据 (restaurantDetail)：**
```json
{
  "id": 1,
  "name": "全聚德烤鸭店",
  "cover": "https://picsum.photos/750/400?random=40",
  "images": [
    "https://picsum.photos/750/400?random=40",
    "https://picsum.photos/750/400?random=45",
    "https://picsum.photos/750/400?random=46"
  ],
  "rating": 4.6,
  "reviewCount": 4500,
  "cuisineType": "京菜",
  "address": "北京市东城区前门大街30号",
  "phone": "010-63023018",
  "openTime": "10:30-21:30",
  "description": "全聚德创建于1864年，是中华老字号...",
  "包厢": "有（需预约）",
  "停车场": "有",
  "人均消费": 150.00,
  "menu": [
    {
      "category": "招牌菜",
      "items": [
        {
          "id": 1,
          "name": "北京烤鸭",
          "price": 268.00,
          "cover": "https://picsum.photos/200/150?random=50",
          "description": "招牌菜品，皮脆肉嫩"
        },
        {
          "id": 2,
          "name": "盐水鸭肝",
          "price": 68.00,
          "cover": "https://picsum.photos/200/150?random=51",
          "description": "传统风味"
        }
      ]
    },
    {
      "category": "凉菜",
      "items": [
        {
          "id": 3,
          "name": "芥末鸭掌",
          "price": 48.00,
          "cover": "https://picsum.photos/200/150?random=52",
          "description": "爽口开胃"
        }
      ]
    }
  ]
}
```

---

## 六、门票预订模块

### 6.1 业务流程
```
┌─────────────┐
│  票种列表   │ ──── 选择票种 ────▶ ┌─────────────┐
│  (tickets)  │                    │  预订确认    │
└─────────────┘                    │ (ticket-order)│
                                   └──────┬──────┘
                                          │
                                   选择日期/数量
                                          │
                                          ▼
                                   ┌─────────────┐
                                   │   支付      │
                                   └──────┬──────┘
                                          │
                    ┌─────────────────────┼─────────────────────┐
                    ▼                     ▼                     ▼
              ┌──────────┐         ┌──────────┐         ┌──────────┐
              │ 支付成功  │         │ 待支付    │         │ 支付失败  │
              └────┬─────┘         └──────────┘         └──────────┘
                   │
                   ▼
             ┌──────────┐
             │ 电子票夹  │─────▶ ┌──────────┐
             │ (wallet) │       │ 扫码核销  │
             └──────────┘        │ (verify) │
                                 └──────────┘
```

### 6.2 模拟数据

**票种列表数据 (ticketTypes)：**
```json
[
  {
    "id": 1,
    "name": "故宫博物院 - 成人票",
    "cover": "https://picsum.photos/400/300?random=10",
    "attractionName": "故宫博物院",
    "price": 66.00,
    "originalPrice": 80.00,
    "validity": "指定日期有效",
    "stock": 1000
  },
  {
    "id": 2,
    "name": "故宫博物院 - 学生票",
    "cover": "https://picsum.photos/400/300?random=10",
    "attractionName": "故宫博物院",
    "price": 33.00,
    "originalPrice": 40.00,
    "validity": "指定日期有效",
    "stock": 500,
    "requireStudentCard": true
  },
  {
    "id": 3,
    "name": "八达岭长城 - 成人票",
    "cover": "https://picsum.photos/400/300?random=11",
    "attractionName": "八达岭长城",
    "price": 45.00,
    "originalPrice": 60.00,
    "validity": "指定日期有效",
    "stock": 2000
  }
]
```

**门票订单确认模拟数据 (ticketOrderConfirm)：**
```json
{
  "attraction": {
    "id": 1,
    "name": "故宫博物院",
    "cover": "https://picsum.photos/400/300?random=10",
    "address": "北京市东城区景山前街4号"
  },
  "ticket": {
    "id": 1,
    "name": "成人票",
    "price": 66.00,
    "validity": "2026-03-28",
    "description": "成人（60周岁以下）使用"
  },
  "quantity": 2,
  "visitDate": "2026-03-28",
  "contactName": "王五",
  "contactPhone": "13700137000",
  "totalPrice": 132.00,
  "discount": 0,
  "actualPrice": 132.00,
  "note": "凭此二维码到景区门口核销入场"
}
```

---

## 七、订单模块

### 7.1 订单业务流程
```
┌─────────────────────────────────────────────────────────────────┐
│                          创建订单流程                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   用户操作                  系统处理                    状态变化  │
│   ─────────                ──────────                  ────────  │
│                                                                  │
│   选择商品    ──────▶    填写订单信息      ──────▶    [创建订单] │
│                                                                  │
│   提交订单    ──────▶    跳转支付页面      ──────▶    [待支付]   │
│                                                                  │
│   支付成功    ──────▶    更新订单状态      ──────▶    [已支付]   │
│       │                   生成核销码                               │
│       │                                                        │
│       ▼                                                        │
│   核销码展示  ◀───────                                               │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                          订单状态流转                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   ┌──────────┐    支付成功     ┌──────────┐    核销    ┌──────────┐
│   │ pending  │ ──────────────▶│   paid   │ ─────────▶│   used   │
│   │ (待支付) │                │ (已支付)  │           │ (已核销)  │
│   └──────────┘                └──────────┘           └──────────┘
│        │                                                    ▲
│        │ 取消/超时                                          │
│        ▼                                                    │ 退款
│   ┌──────────┐                                        ┌──────────┐
│   │cancelled │                                        │  refund  │
│   │ (已取消)  │                                        │ (已退款)  │
│   └──────────┘                                        └──────────┘
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### 7.2 订单列表页 (orders.wxml)
```xml
<view class="orders-page">
  <!-- Tab切换 -->
  <view class="tabs">
    <view class="tab {{currentTab === 'all' ? 'active' : ''}}" 
          data-tab="all" bindtap="switchTab">全部</view>
    <view class="tab {{currentTab === 'pending' ? 'active' : ''}}" 
          data-tab="pending" bindtap="switchTab">待支付</view>
    <view class="tab {{currentTab === 'paid' ? 'active' : ''}}" 
          data-tab="paid" bindtap="switchTab">已支付</view>
    <view class="tab {{currentTab === 'used' ? 'active' : ''}}" 
          data-tab="used" bindtap="switchTab">已核销</view>
  </view>

  <!-- 订单列表 -->
  <view class="order-list">
    <view class="order-card" wx:for="{{orders}}" wx:key="id">
      <!-- 订单头部 -->
      <view class="order-header">
        <text class="order-no">订单号: {{item.orderNo}}</text>
        <text class="status {{item.status}}">{{item.statusText}}</text>
      </view>
      
      <!-- 订单内容 -->
      <view class="order-content" bindtap="goDetail" data-id="{{item.id}}">
        <image class="cover" src="{{item.itemImage}}"/>
        <view class="info">
          <text class="name">{{item.itemName}}</text>
          <text class="type">{{item.typeText}}</text>
          <text class="date">出行日期: {{item.visitDate}}</text>
        </view>
        <view class="price">¥{{item.actualPrice}}</view>
      </view>
      
      <!-- 订单操作 -->
      <view class="order-actions">
        <view wx:if="{{item.status === 'pending'}}" class="action-row">
          <text class="countdown">剩余 {{item.countdown}} 支付</text>
          <button type="warn" size="mini" bindtap="cancelOrder">取消</button>
          <button type="primary" size="mini" bindtap="payOrder">去支付</button>
        </view>
        <view wx:if="{{item.status === 'paid'}}" class="action-row">
          <text class="verify-hint">核销码: {{item.verifyCode}}</text>
          <image class="qrcode" src="{{item.qrCode}}" show-menu-by-longpress/>
        </view>
      </view>
    </view>
  </view>
</view>
```

### 7.3 模拟数据

**订单列表数据 (orders)：**
```json
{
  "all": [
    {
      "id": 1,
      "orderNo": "ORD2026032800001",
      "type": "ticket",
      "itemName": "故宫博物院 - 成人票",
      "itemImage": "https://picsum.photos/200/150?random=10",
      "quantity": 2,
      "unitPrice": 66.00,
      "actualPrice": 132.00,
      "status": "paid",
      "statusText": "已支付",
      "visitDate": "2026-03-28",
      "verifyCode": "GUGONG28",
      "qrCode": "data:image/png;base64,...",
      "createTime": "2026-03-27 10:30:00",
      "payTime": "2026-03-27 10:35:00"
    },
    {
      "id": 2,
      "orderNo": "ORD2026032700002",
      "type": "hotel",
      "itemName": "北京王府半岛酒店 - 豪华大床房",
      "itemImage": "https://picsum.photos/200/150?random=20",
      "quantity": 1,
      "unitPrice": 888.00,
      "actualPrice": 1776.00,
      "status": "pending",
      "statusText": "待支付",
      "visitDate": "2026-03-28",
      "countdown": "23:45:30",
      "createTime": "2026-03-27 11:00:00"
    },
    {
      "id": 3,
      "orderNo": "ORD2026032600003",
      "type": "restaurant",
      "itemName": "全聚德烤鸭店",
      "itemImage": "https://picsum.photos/200/150?random=40",
      "quantity": 3,
      "unitPrice": 268.00,
      "actualPrice": 804.00,
      "status": "used",
      "statusText": "已核销",
      "visitDate": "2026-03-26",
      "verifyCode": "QUANJU26",
      "createTime": "2026-03-25 18:00:00",
      "payTime": "2026-03-25 18:05:00",
      "verifyTime": "2026-03-26 12:30:00"
    }
  ],
  "pending": [
    {
      "id": 2,
      "orderNo": "ORD2026032700002",
      "type": "hotel",
      "itemName": "北京王府半岛酒店 - 豪华大床房",
      "itemImage": "https://picsum.photos/200/150?random=20",
      "quantity": 1,
      "actualPrice": 1776.00,
      "status": "pending",
      "statusText": "待支付",
      "countdown": "23:45:30",
      "createTime": "2026-03-27 11:00:00"
    }
  ],
  "paid": [
    {
      "id": 1,
      "orderNo": "ORD2026032800001",
      "type": "ticket",
      "itemName": "故宫博物院 - 成人票",
      "itemImage": "https://picsum.photos/200/150?random=10",
      "quantity": 2,
      "actualPrice": 132.00,
      "status": "paid",
      "statusText": "已支付",
      "visitDate": "2026-03-28",
      "verifyCode": "GUGONG28",
      "qrCode": "data:image/png;base64,...",
      "createTime": "2026-03-27 10:30:00"
    }
  ],
  "used": [
    {
      "id": 3,
      "orderNo": "ORD2026032600003",
      "type": "restaurant",
      "itemName": "全聚德烤鸭店",
      "itemImage": "https://picsum.photos/200/150?random=40",
      "quantity": 3,
      "actualPrice": 804.00,
      "status": "used",
      "statusText": "已核销",
      "visitDate": "2026-03-26",
      "verifyTime": "2026-03-26 12:30:00"
    }
  ]
}
```

**订单详情数据 (orderDetail)：**
```json
{
  "id": 1,
  "orderNo": "ORD2026032800001",
  "type": "ticket",
  "typeText": "门票",
  "itemName": "故宫博物院 - 成人票",
  "itemImage": "https://picsum.photos/200/150?random=10",
  "quantity": 2,
  "unitPrice": 66.00,
  "totalPrice": 132.00,
  "actualPrice": 132.00,
  "status": "paid",
  "statusText": "已支付",
  "visitDate": "2026-03-28",
  "verifyCode": "GUGONG28",
  "qrCode": "data:image/png;base64,...",
  "contactName": "王五",
  "contactPhone": "13700137000",
  "createTime": "2026-03-27 10:30:00",
  "payTime": "2026-03-27 10:35:00",
  "verifyTime": null,
  "remark": "凭此二维码到景区门口核销入场"
}
```

---

## 八、电子票夹模块

### 8.1 页面路径
`pages/ticket-wallet/ticket-wallet`

### 8.2 页面结构
```
┌────────────────────────────────────┐
│ 📋 我的电子票夹                      │
├────────────────────────────────────┤
│ ┌────────────────────────────────┐ │
│ │ 🎫 故宫博物院                    │ │
│ │ 成人票 × 2                      │ │
│ │ ────────────────────────────    │ │
│ │ 出游日期: 2026-03-28            │ │
│ │                                    │ │
│ │  ┌─────────┐                     │ │
│ │  │ 二维码  │   GUGONG28          │ │
│ │  │ (QR码)  │   (数字码)          │ │
│ │  └─────────┘                     │ │
│ │                                    │ │
│ │  状态: ✅ 有效                    │ │
│ └────────────────────────────────┘ │
│                                    │
│ ┌────────────────────────────────┐ │
│ │ 🎫 北京欢乐谷                   │ │
│ │ 成人票 × 1                      │ │
│ │ ────────────────────────────    │ │
│ │ 出游日期: 2026-03-29            │ │
│ │ 状态: ⏳ 待出行                  │ │
│ └────────────────────────────────┘ │
└────────────────────────────────────┘
```

### 8.3 核销码展示模拟数据
```json
{
  "id": 1,
  "itemName": "故宫博物院 - 成人票",
  "quantity": 2,
  "visitDate": "2026-03-28",
  "verifyCode": "GUGONG28",
  "verifyCodeDisplay": "G U G O N G 2 8",
  "qrCode": "data:image/png;base64,iVBORw0KGgo...",
  "status": "valid",
  "statusText": "有效",
  "statusColor": "#67C23A",
  "tip": "出示此二维码或数字码给工作人员扫描核销"
}
```

---

## 九、优惠券模块

### 9.1 业务流程
```
┌─────────────┐
│ 优惠券列表   │ ◀──── 领券 ────── ┌─────────────┐
│ (coupons)   │                  │ 领券中心    │
└──────┬──────┘                  │ (claim)     │
       │                          └─────────────┘
       │领取成功
       ▼
┌─────────────┐     ┌─────────────┐
│ 我的优惠券   │ ──▶ │ 订单确认页  │
│(my-coupons) │     │  使用优惠券 │
└─────────────┘     └─────────────┘
```

### 9.2 模拟数据

**优惠券列表数据 (coupons)：**
```json
{
  "available": [
    {
      "id": 1,
      "name": "新人专享券",
      "type": "cash",
      "discount": 20,
      "minAmount": 100,
      "validFrom": "2026-03-01",
      "validTo": "2026-03-31",
      "status": "可领取",
      "stock": 1000,
      "claimed": false
    },
    {
      "id": 2,
      "name": "门票满减券",
      "type": "cash",
      "discount": 10,
      "minAmount": 50,
      "validFrom": "2026-03-01",
      "validTo": "2026-03-31",
      "status": "可领取",
      "stock": 500,
      "claimed": false
    }
  ],
  "myCoupons": [
    {
      "id": 3,
      "name": "酒店专用券",
      "type": "cash",
      "discount": 100,
      "minAmount": 500,
      "validFrom": "2026-03-01",
      "validTo": "2026-03-31",
      "status": "unused",
      "statusText": "未使用",
      "claimTime": "2026-03-25 10:00:00"
    },
    {
      "id": 4,
      "name": "餐饮满减券",
      "type": "cash",
      "discount": 30,
      "minAmount": 100,
      "validFrom": "2026-03-01",
      "validTo": "2026-03-31",
      "status": "used",
      "statusText": "已使用",
      "useTime": "2026-03-26 12:30:00",
      "usedOrderNo": "ORD2026032600003"
    }
  ]
}
```

---

## 十、后台管理模块

### 10.1 核销管理流程
```
┌─────────────────────────────────────────────────────────────────┐
│                        后台核销管理流程                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐                                               │
│  │  扫码核销     │ ◀── 扫描/输入核销码                           │
│  │ (Scanner)    │                                               │
│  └──────┬───────┘                                               │
│         │                                                       │
│         ▼                                                       │
│  ┌──────────────┐     ┌──────────────┐                          │
│  │  查询订单     │ ──▶ │  订单信息    │                          │
│  │  verify/code │     │  显示确认    │                          │
│  └──────────────┘     └──────┬───────┘                          │
│                               │                                  │
│                        ┌──────┴───────┐                          │
│                        │              │                          │
│                        ▼              ▼                          │
│               ┌──────────────┐ ┌──────────────┐                  │
│               │   订单已核销  │ │  确认核销    │                  │
│               │   (used)     │ │  (paid)     │                  │
│               └──────────────┘ └──────┬───────┘                  │
│                                       │                          │
│                                       ▼                          │
│                               ┌──────────────┐                   │
│                               │  核销成功    │                   │
│                               │  更新状态    │                   │
│                               │  记录日志    │                   │
│                               └──────────────┘                   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### 10.2 后台订单列表页 (Orders.vue)
```vue
<template>
  <div class="orders-page">
    <el-card>
      <template #header>
        <div class="header">
          <span>订单管理</span>
          <el-select v-model="status" placeholder="订单状态" clearable>
            <el-option label="全部" value=""/>
            <el-option label="待支付" value="pending"/>
            <el-option label="已支付" value="paid"/>
            <el-option label="已核销" value="used"/>
            <el-option label="已退款" value="refund"/>
            <el-option label="已取消" value="cancelled"/>
          </el-select>
        </div>
      </template>

      <el-table :data="orders" stripe>
        <el-table-column prop="orderNo" label="订单号" width="180"/>
        <el-table-column prop="type" label="类型" width="80">
          <template #default="{ row }">
            <el-tag>{{ typeMap[row.type] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="itemName" label="商品" min-width="150"/>
        <el-table-column prop="quantity" label="数量" width="60"/>
        <el-table-column prop="actualPrice" label="实付金额" width="100">
          <template #default="{ row }">¥{{ row.actualPrice }}</template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="80">
          <template #default="{ row }">
            <el-tag :type="statusTypeMap[row.status]">
              {{ statusMap[row.status] }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="verifyCode" label="核销码" width="120">
          <template #default="{ row }">
            <span v-if="row.verifyCode" class="verify-code">
              {{ row.verifyCode }}
            </span>
            <el-button v-else size="small" @click="generateCode(row)">
              生成核销码
            </el-button>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="下单时间" width="160"/>
        <el-table-column label="操作" width="120">
          <template #default="{ row }">
            <el-button type="primary" link @click="viewDetail(row)">
              详情
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="page"
        :total="total"
        :page-size="20"
        layout="total, prev, pager, next"
      />
    </el-card>
  </div>
</template>
```

### 10.3 后台扫码核销页 (Scanner.vue)
```vue
<template>
  <div class="scanner-page">
    <el-row :gutter="20">
      <el-col :span="12">
        <el-card class="scan-card">
          <template #header>🔍 扫码核销</template>
          
          <el-input
            v-model="verifyCode"
            placeholder="输入核销码"
            size="large"
            @keyup.enter="handleVerify"
          />
          <el-button type="primary" size="large" @click="handleVerify">
            核销验证
          </el-button>
        </el-card>

        <el-card v-if="orderInfo" class="order-card">
          <template #header>
            <span>📋 订单信息</span>
            <el-tag :type="getStatusType(orderInfo.status)">
              {{ getStatusText(orderInfo.status) }}
            </el-tag>
          </template>
          
          <el-descriptions :column="2" border>
            <el-descriptions-item label="订单号">
              {{ orderInfo.orderNo }}
            </el-descriptions-item>
            <el-descriptions-item label="商品">
              {{ orderInfo.itemName }}
            </el-descriptions-item>
            <el-descriptions-item label="数量">
              × {{ orderInfo.quantity }}
            </el-descriptions-item>
            <el-descriptions-item label="实付">
              ¥{{ orderInfo.actualPrice }}
            </el-descriptions-item>
          </el-descriptions>

          <el-button 
            v-if="orderInfo.status === 'paid'" 
            type="success" 
            size="large" 
            @click="handleConfirmVerify"
          >
            ✅ 确认核销
          </el-button>
        </el-card>
      </el-col>

      <el-col :span="12">
        <el-row :gutter="16">
          <el-col :span="12">
            <div class="stat-box success">
              <div class="stat-value">{{ todayStats.success }}</div>
              <div class="stat-label">今日核销</div>
            </div>
          </el-col>
          <el-col :span="12">
            <div class="stat-box danger">
              <div class="stat-value">{{ todayStats.failed }}</div>
              <div class="stat-label">核销失败</div>
            </div>
          </el-col>
        </el-row>

        <el-card>
          <template #header>📜 今日核销记录</template>
          <el-table :data="todayLogs" max-height="400">
            <el-table-column prop="orderNo" label="订单号"/>
            <el-table-column prop="itemName" label="商品"/>
            <el-table-column prop="result" label="结果">
              <template #default="{ row }">
                <el-tag :type="row.result === 'success' ? 'success' : 'danger'">
                  {{ row.result === 'success' ? '成功' : '失败' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="createTime" label="时间"/>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>
```

---

## 十一、数据统计模块

### 11.1 模拟数据

**今日统计 (todayStats)：**
```json
{
  "totalOrders": 156,
  "totalRevenue": 45680.00,
  "paidOrders": 89,
  "usedOrders": 67,
  "pendingOrders": 15,
  "refundOrders": 3,
  "todayNewUsers": 28,
  "todayCouponUsed": 45
}
```

**订单统计 (orderStats)：**
```json
{
  "weekData": [
    {"date": "03-21", "orders": 120, "revenue": 35600},
    {"date": "03-22", "orders": 145, "revenue": 42300},
    {"date": "03-23", "orders": 132, "revenue": 38900},
    {"date": "03-24", "orders": 168, "revenue": 48200},
    {"date": "03-25", "orders": 156, "revenue": 45680},
    {"date": "03-26", "orders": 178, "revenue": 51200},
    {"date": "03-27", "orders": 89, "revenue": 26700}
  ],
  "byType": [
    {"type": "ticket", "count": 456, "revenue": 29800},
    {"type": "hotel", "count": 234, "revenue": 156000},
    {"type": "restaurant", "count": 189, "revenue": 28350}
  ]
}
```

---

*文档版本: 1.0*
*最后更新: 2026-03-27*
