# 智慧旅游项目 - 完整项目文档

> 最后更新: 2026-03-27

---

## 一、项目概述

### 1.1 项目名称
智慧旅游系统 (Smart Tourism System)

### 1.2 项目定位
为旅游景区/商家提供一体化的小程序+后台管理解决方案。

### 1.3 技术架构

```
┌─────────────────────────────────────────────────────────────┐
│                        小程序端                              │
│              (微信云开发，免域名+支付)                        │
└─────────────────────────┬───────────────────────────────────┘
                          │
    ┌─────────────────────┴─────────────────────┐
    │                                         │
    ▼                                         ▼
┌─────────────┐                          ┌─────────────┐
│ 用户端API   │                          │ 管理端API    │
│  :3001      │                          │   :3000      │
└──────┬──────┘                          └──────┬──────┘
       │                                        │
       └────────────────┬───────────────────────┘
                        ▼
               ┌─────────────┐
               │    MySQL    │
               │  tourist_db │
               └─────────────┘
```

### 1.4 服务端口清单

| 端口 | 服务 | 文件 | 状态 | 说明 |
|------|------|------|------|------|
| 3000 | 管理端API | admin-server/src/app.js | ✅ 运行中 | 后台管理系统数据接口 |
| 3001 | 用户端API | admin-server/src/app-user.js | ⏳ 待启动 | 小程序数据接口 |
| 3306 | MySQL数据库 | - | ✅ 运行中 | tourist_db |
| 8080 | 后台管理Web | admin-web | ✅ 运行中 | Vue前端页面 |

---

## 二、功能模块

### 2.1 小程序端 (tourist-app)

**页面清单：**

| 页面 | 路径 | 功能 | 状态 |
|------|------|------|------|
| 首页 | pages/index/index | 轮播图/景点/酒店/餐饮入口 | ✅ 完成 |
| 景点列表 | pages/attractions/attractions | 景点列表/详情/预订 | ✅ 完成 |
| 酒店列表 | pages/hotels/hotels | 酒店列表/详情/预订 | ✅ 完成 |
| 餐饮列表 | pages/dining/dining | 餐厅列表/详情/预订 | ✅ 完成 |
| 门票预订 | pages/tickets/tickets | 门票列表/预订 | ✅ 完成 |
| 订单列表 | pages/orders/orders | 全部订单/待支付/已支付 | ✅ 完成 |
| 订单详情 | pages/order-detail/order-detail | 订单信息/核销码展示 | ✅ 完成 |
| 电子票夹 | pages/ticket-wallet/ticket-wallet | 门票订单/核销码 | ✅ 完成 |
| 优惠券 | pages/coupons/coupons | 优惠券领取/使用 | ✅ 完成 |
| 我的收藏 | pages/favorites/favorites | 收藏列表 | ✅ 完成 |
| 评价页面 | pages/reviews/reviews | 评价列表 | ✅ 完成 |
| 个人中心 | pages/profile/profile | 用户信息/功能入口 | ✅ 完成 |
| 编辑资料 | pages/profile-edit/profile-edit | 修改昵称/头像 | ✅ 完成 |
| 扫码核销 | pages/verify/verify | 扫描核销 | 🔧 待完善 |
| 帮助页面 | pages/help/help | 帮助信息 | ✅ 完成 |
| 设置页面 | pages/settings/settings | 设置选项 | ✅ 完成 |
| 登录页面 | pages/login/login | 用户登录 | ✅ 完成 |

### 2.2 后台管理端 (admin-web)

**页面清单：**

| 页面 | 路径 | 功能 | 状态 |
|------|------|------|------|
| 登录 | Login.vue | 管理员登录 | ✅ 完成 |
| 管理面板 | Dashboard.vue | 数据统计/概览 | ✅ 完成 |
| **景点管理** | | | |
| 景点列表 | Attractions.vue | 景点CRUD | ✅ 完成 |
| 票种管理 | AttractionTicketTypes.vue | 票种设置 | ✅ 完成 |
| 库存管理 | AttractionInventory.vue | 库存管理 | ✅ 完成 |
| **酒店管理** | | | |
| 酒店列表 | Hotels.vue | 酒店CRUD | ✅ 完成 |
| 房型管理 | HotelRoomTypes.vue | 房型/价格 | ✅ 完成 |
| 价格设置 | HotelPriceSettings.vue | 价格日历 | 🔧 待完善 |
| **餐饮管理** | | | |
| 餐厅列表 | Restaurants.vue | 餐厅CRUD | ✅ 完成 |
| 菜单管理 | RestaurantMenu.vue | 菜单管理 | 🔧 待完善 |
| **订单管理** | | | |
| 订单列表 | Orders.vue | 全部订单 | ✅ 完成 |
| **核销管理** | | | |
| 核销管理 | VerifyManage.vue | 核销码管理 | ✅ 完成 |
| 扫码核销 | Scanner.vue | 扫码验证 | ✅ 完成 |
| 核销员管理 | VerifierManage.vue | 核销员CRUD | ✅ 完成 |
| 核销记录 | VerifyLogs.vue | 核销历史 | ✅ 完成 |
| 核销统计 | Stats.vue | 统计数据 | ✅ 完成 |
| **用户管理** | | | |
| 用户列表 | Users.vue | 用户管理 | ✅ 完成 |
| **营销管理** | | | |
| 轮播图管理 | Banners.vue | 首页轮播图 | ✅ 完成 |
| 热门推荐 | HotManagement.vue | 热门推荐 | ✅ 完成 |
| 优惠券管理 | Coupons.vue | 优惠券CRUD | ✅ 完成 |
| **商家管理** | | | |
| 商家入驻 | BusinessLogin.vue | 商家入驻 | 🔧 待完善 |
| 商家列表 | BusinessUsers.vue | 商家管理 | 🔧 待完善 |
| 商家面板 | MerchantDashboard.vue | 商家数据 | 🔧 待完善 |
| **财务管理** | | | |
| 收入报表 | finance/Income.vue | 收入统计 | 🔧 待完善 |
| 对账管理 | finance/Reconciliation.vue | 账务核对 | 🔧 待完善 |
| **系统管理** | | | |
| 系统设置 | Settings.vue | 系统配置 | 🔧 待完善 |
| 菜单管理 | system/Menus.vue | 菜单配置 | 🔧 待完善 |
| 角色管理 | system/Roles.vue | 角色权限 | 🔧 待完善 |
| 操作日志 | system/Logs.vue | 日志查询 | 🔧 待完善 |
| 公告管理 | system/Announcements.vue | 公告发布 | 🔧 待完善 |
| 报表中心 | system/Reports.vue | 数据报表 | 🔧 待完善 |
| 图片管理 | ImageManagement.vue | 图片库 | 🔧 待完善 |

**说明：** ✅ 已完成  🔧 待完善

---

## 三、API接口文档

### 3.1 用户端API (app-user.js - :3001)

**基础信息：**
- 基础路径: `http://192.168.1.69:3001/api`

**认证方式：**
- Header: `Authorization: Bearer <token>`

---

#### 3.1.1 认证模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 登录 | POST | /auth/login | 用户登录 |
| 注册 | POST | /auth/register | 用户注册 |
| 发送验证码 | POST | /auth/send-code | 发送短信验证码 |
| 重置密码 | POST | /auth/reset-password | 重置密码 |

**登录请求：**
```json
POST /api/auth/login
{
  "phone": "18142322608",
  "password": "test123"
}
```

**登录响应：**
```json
{
  "code": 0,
  "message": "登录成功",
  "data": {
    "token": "eyJhbGci...",
    "userInfo": {
      "id": 1,
      "nickname": "用户昵称",
      "phone": "18142322608",
      "avatar": "https://..."
    }
  }
}
```

---

#### 3.1.2 首页模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 获取轮播图 | GET | /banners | 首页轮播图列表 |
| 获取热门推荐 | GET | /hot-items | 热门推荐列表 |
| 获取景点列表 | GET | /attractions | 景点列表 |
| 获取景点详情 | GET | /attractions/:id | 景点详情 |

---

#### 3.1.3 景点模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 获取景点列表 | GET | /attractions | 景点列表(分页) |
| 获取景点详情 | GET | /attractions/:id | 景点详情 |
| 获取票种列表 | GET | /attraction-tickets/:attractionId | 票种列表 |

**景点列表响应：**
```json
{
  "code": 0,
  "data": {
    "list": [
      {
        "id": 1,
        "name": "故宫博物院",
        "cover": "https://...",
        "rating": 4.8,
        "reviewCount": 1000,
        "openTime": "09:00-17:00",
        "price": 66.00
      }
    ],
    "total": 20
  }
}
```

---

#### 3.1.4 酒店模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 获取酒店列表 | GET | /hotels | 酒店列表(分页) |
| 获取酒店详情 | GET | /hotels/:id | 酒店详情 |
| 获取房型列表 | GET | /hotel-rooms/:hotelId | 房型列表 |

---

#### 3.1.5 餐饮模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 获取餐厅列表 | GET | /restaurants | 餐厅列表(分页) |
| 获取餐厅详情 | GET | /restaurants/:id | 餐厅详情 |

---

#### 3.1.6 订单模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 创建订单 | POST | /orders | 创建订单 |
| 订单列表 | GET | /orders | 用户订单列表 |
| 订单详情 | GET | /orders/:id | 订单详情 |
| 取消订单 | POST | /orders/:id/cancel | 取消订单 |
| 核销码验证 | POST | /verify | 验证核销码 |

**创建订单请求：**
```json
POST /api/orders
{
  "type": "ticket",
  "itemId": 1,
  "quantity": 2,
  "visitDate": "2026-03-28",
  "contactName": "张三",
  "contactPhone": "13800138000"
}
```

---

#### 3.1.7 优惠券模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 优惠券列表 | GET | /coupons | 可领取优惠券 |
| 领取优惠券 | POST | /coupons/:id/claim | 领取优惠券 |
| 我的优惠券 | GET | /my-coupons | 已领取优惠券 |
| 使用优惠券 | POST | /coupons/use | 使用优惠券 |

---

#### 3.1.8 用户模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 获取用户信息 | GET | /user/profile | 用户信息 |
| 更新用户信息 | POST | /user/profile | 更新信息 |
| 我的收藏 | GET | /favorites | 收藏列表 |
| 添加收藏 | POST | /favorites | 添加收藏 |
| 取消收藏 | DELETE | /favorites/:id | 取消收藏 |

---

### 3.2 管理端API (app.js - :3000)

**基础信息：**
- 基础路径: `http://192.168.1.69:3000/api`

**认证方式：**
- Header: `Authorization: Bearer <token>`

**测试账号：** admin / admin123

---

#### 3.2.1 认证模块

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 登录 | POST | /auth/login | 管理员登录 |
| 当前用户 | GET | /auth/current | 当前登录用户 |

---

#### 3.2.2 景点管理

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 景点列表 | GET | /attractions | 景点列表 |
| 添加景点 | POST | /attractions | 添加景点 |
| 更新景点 | PUT | /attractions/:id | 更新景点 |
| 删除景点 | DELETE | /attractions/:id | 删除景点 |
| 票种列表 | GET | /attraction-tickets | 票种列表 |
| 添加票种 | POST | /attraction-tickets | 添加票种 |
| 更新票种 | PUT | /attraction-tickets/:id | 更新票种 |
| 删除票种 | DELETE | /attraction-tickets/:id | 删除票种 |

---

#### 3.2.3 酒店管理

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 酒店列表 | GET | /hotels | 酒店列表 |
| 添加酒店 | POST | /hotels | 添加酒店 |
| 更新酒店 | PUT | /hotels/:id | 更新酒店 |
| 删除酒店 | DELETE | /hotels/:id | 删除酒店 |
| 房型列表 | GET | /hotel-rooms | 房型列表 |
| 添加房型 | POST | /hotel-rooms | 添加房型 |
| 更新房型 | PUT | /hotel-rooms/:id | 更新房型 |
| 删除房型 | DELETE | /hotel-rooms/:id | 删除房型 |

---

#### 3.2.4 餐饮管理

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 餐厅列表 | GET | /restaurants | 餐厅列表 |
| 添加餐厅 | POST | /restaurants | 添加餐厅 |
| 更新餐厅 | PUT | /restaurants/:id | 更新餐厅 |
| 删除餐厅 | DELETE | /restaurants/:id | 删除餐厅 |

---

#### 3.2.5 订单管理

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 订单列表 | GET | /orders | 订单列表(分页/筛选) |
| 订单详情 | GET | /orders/:id | 订单详情 |
| 核销码生成 | POST | /verify/generate | 生成核销码 |

---

#### 3.2.6 核销管理

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 核销码验证 | POST | /verify/code | 验证核销码 |
| 执行核销 | POST | /verify/execute | 执行核销 |
| 核销记录 | GET | /verify/logs | 核销日志 |
| 核销统计 | GET | /verify/stats | 统计数据 |
| 核销员列表 | GET | /verify/staff | 核销员列表 |
| 添加核销员 | POST | /verify/staff | 添加核销员 |
| 更新核销员 | PUT | /verify/staff/:id | 更新核销员 |
| 删除核销员 | DELETE | /verify/staff/:id | 删除核销员 |

---

#### 3.2.7 用户管理

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 用户列表 | GET | /users | 用户列表 |
| 用户详情 | GET | /users/:id | 用户详情 |

---

#### 3.2.8 营销管理

| 接口 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 轮播图列表 | GET | /banners | 轮播图列表 |
| 添加轮播图 | POST | /banners | 添加轮播图 |
| 更新轮播图 | PUT | /banners/:id | 更新轮播图 |
| 删除轮播图 | DELETE | /banners/:id | 删除轮播图 |
| 热门推荐列表 | GET | /hot-items | 热门推荐 |
| 添加热门推荐 | POST | /hot-items | 添加热门推荐 |
| 更新热门推荐 | PUT | /hot-items/:id | 更新热门推荐 |
| 删除热门推荐 | DELETE | /hot-items/:id | 删除热门推荐 |
| 优惠券列表 | GET | /coupons | 优惠券列表 |
| 添加优惠券 | POST | /coupons | 添加优惠券 |
| 更新优惠券 | PUT | /coupons/:id | 更新优惠券 |
| 删除优惠券 | DELETE | /coupons/:id | 删除优惠券 |

---

## 四、数据库设计

### 4.1 数据库ER图

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   users    │     │   orders    │     │  attractions│
├─────────────┤     ├─────────────┤     ├─────────────┤
│ id          │────▶│ user_id     │     │ id          │
│ nickname    │     │ id          │◀────│ item_id     │
│ phone       │     │ type        │     │ name        │
│ avatar      │     │ item_id     │     │ cover       │
│ create_time │     │ item_name   │     │ rating      │
└─────────────┘     │ quantity    │     │ open_time   │
                    │ price       │     └─────────────┘
                    │ status      │
                    │ verify_code │     ┌─────────────┐
                    └─────────────┘     │   hotels    │
                                        ├─────────────┤
┌─────────────┐     ┌─────────────┐     │ id          │
│  coupons    │     │ order_items │     │ name        │
├─────────────┤     ├─────────────┤     │ cover       │
│ id          │◀────│ order_id    │     │ address     │
│ name        │     │ item_id     │     │ rating      │
│ type        │     │ item_name   │     └─────────────┘
│ discount    │     └─────────────┘
│ start_date  │           │
│ end_date    │           ▼
└─────────────┘     ┌─────────────┐
                    │   verify    │
┌─────────────┐     │   _logs     │
│ favorites   │     ├─────────────┤
├─────────────┤     │ id          │
│ id          │     │ order_id    │
│ user_id     │     │ verify_code │
│ type        │     │ result      │
│ item_id     │     │ operator_id │
│ create_time │     │ create_time │
└─────────────┘     └─────────────┘
```

### 4.2 数据表清单

| 表名 | 说明 | 主要字段 |
|------|------|----------|
| users | 用户表 | id, nickname, phone, avatar, password |
| attractions | 景点表 | id, name, cover, description, rating, open_time, price |
| hotels | 酒店表 | id, name, cover, address, rating, star |
| hotel_rooms | 房型表 | id, hotel_id, name, price, stock |
| restaurants | 餐厅表 | id, name, cover, address, rating, cuisine_type |
| orders | 订单表 | id, user_id, type, item_id, quantity, price, status, verify_code |
| order_items | 订单项表 | id, order_id, item_id, item_name, quantity, price |
| coupons | 优惠券表 | id, name, type, discount, start_date, end_date |
| user_coupons | 用户优惠券表 | id, user_id, coupon_id, status, claim_time |
| favorites | 收藏表 | id, user_id, type, item_id, create_time |
| banners | 轮播图表 | id, image, link, sort, status |
| hot_items | 热门推荐表 | id, type, item_id, sort |
| attraction_tickets | 票种表 | id, attraction_id, name, price, stock |
| verify_logs | 核销记录表 | id, order_id, verify_code, result, operator_id, create_time |
| verify_staff | 核销员表 | id, name, phone, status, create_time |

### 4.3 订单状态流程

```
┌──────────┐    支付成功     ┌──────────┐   核销    ┌──────────┐
│ pending  │───────────────▶│  paid    │─────────▶│   used   │
└──────────┘               └──────────┘          └──────────┘
     │                         │
     │ 取消/超时                │ 退款
     ▼                         ▼
┌──────────┐              ┌──────────┐
│cancelled │              │  refund  │
└──────────┘              └──────────┘
```

---

## 五、项目启动指南

### 5.1 环境要求

- Node.js >= 16
- MySQL >= 8.0
- 微信开发者工具

### 5.2 启动步骤

**步骤1：启动MySQL数据库**
```bash
# Windows
net start MySQL80

# 或使用phpStudy
```

**步骤2：启动管理端API (3000)**
```bash
cd C:\Users\Administrator\tourist-admin\admin-server
node src\app.js
```

**步骤3：启动用户端API (3001)**
```bash
cd C:\Users\Administrator\tourist-admin\admin-server
node src\app-user.js
```

**步骤4：启动后台管理Web (8080)**
```bash
cd C:\Users\Administrator\tourist-admin\admin-web
npm run serve
```

**步骤5：打开微信开发者工具**
- 项目目录: `C:\Users\Administrator\tourist-admin\tourist-app`
- AppID: 使用自己的小程序AppID

---

## 六、测试账号

### 6.1 管理后台
- 登录地址: `http://192.168.1.69:8080`
- 用户名: `admin`
- 密码: `admin123`

### 6.2 小程序端
- 测试用户: `18142322608`
- 密码: `test123`

---

## 七、已完成功能清单

### 7.1 小程序端 ✅
- [x] 首页轮播图/导航
- [x] 景点列表/详情/预订
- [x] 酒店列表/详情/预订
- [x] 餐厅列表/详情/预订
- [x] 门票预订
- [x] 订单创建/支付/取消
- [x] 订单列表/详情
- [x] 电子票夹/核销码展示
- [x] 优惠券领取/使用
- [x] 用户收藏
- [x] 用户评价
- [x] 个人中心
- [x] 登录注册

### 7.2 后台管理端 ✅
- [x] 管理员登录
- [x] 数据统计面板
- [x] 景点管理/票种管理
- [x] 酒店管理/房型管理
- [x] 餐厅管理
- [x] 订单管理
- [x] 核销管理/扫码核销
- [x] 核销员管理
- [x] 核销记录查询
- [x] 核销统计
- [x] 用户管理
- [x] 轮播图管理
- [x] 热门推荐管理
- [x] 优惠券管理

### 7.3 待完善功能 🔧
- [ ] 商家入驻/商家后台
- [ ] 财务报表/对账
- [ ] 系统设置/角色权限
- [ ] 操作日志
- [ ] 消息推送
- [ ] 微信支付对接
- [ ] 短信服务对接

---

## 八、项目结构

```
C:\Users\Administrator\tourist-admin\
├── admin-server/              # 后端服务
│   ├── src/
│   │   ├── app.js            # 管理端API (3000)
│   │   ├── app-user.js       # 用户端API (3001)
│   │   ├── config/
│   │   │   └── database.js    # 数据库配置
│   │   ├── db/
│   │   │   └── database.js    # 数据库连接
│   │   ├── middleware/
│   │   │   └── auth.js        # 认证中间件
│   │   └── routes/            # 路由模块
│   │       ├── attractions.js
│   │       ├── hotels.js
│   │       ├── restaurants.js
│   │       ├── orders.js
│   │       ├── verify.js
│   │       ├── coupons.js
│   │       ├── users.js
│   │       ├── banners.js
│   │       ├── hotItems.js
│   │       ├── auth.js
│   │       └── ...
│   └── package.json
│
├── admin-web/                # 后台管理前端
│   ├── src/
│   │   ├── views/            # 页面组件
│   │   │   ├── Dashboard.vue
│   │   │   ├── Attractions.vue
│   │   │   ├── Hotels.vue
│   │   │   ├── Restaurants.vue
│   │   │   ├── Orders.vue
│   │   │   ├── verify/
│   │   │   │   ├── Scanner.vue    # 扫码核销
│   │   │   │   └── ...
│   │   │   └── ...
│   │   ├── router/
│   │   │   └── index.js
│   │   └── main.js
│   ├── vue.config.js         # Vue配置
│   └── package.json
│
├── tourist-app/             # 小程序前端
│   ├── pages/
│   │   ├── index/            # 首页
│   │   ├── attractions/       # 景点
│   │   ├── hotels/           # 酒店
│   │   ├── dining/           # 餐饮
│   │   ├── orders/           # 订单
│   │   ├── tickets/         # 门票
│   │   ├── verify/          # 核销
│   │   └── ...
│   ├── app.js               # 小程序入口
│   ├── app.json             # 小程序配置
│   ├── project.config.json  # 项目配置
│   └── utils/
│       ├── api.js           # API封装
│       └── request.js       # 请求封装
│
└── PROJECT-DOC.md            # 本文档
```

---

## 九、接口字段映射

### 9.1 常见问题：字段命名风格

**问题：** 数据库使用下划线(user_id)，前端使用驼峰(userId)

**解决：** 在API层做字段映射

**映射规则：**
| 数据库字段 | API响应字段 |
|-----------|------------|
| order_no | orderNo |
| verify_code | verifyCode |
| contact_name | contactName |
| contact_phone | contactPhone |
| item_name | itemName |
| item_image | itemImage |
| actual_price | actualPrice |
| create_time | createTime |
| update_time | updateTime |
| visit_date | visitDate |
| pay_time | payTime |
| verify_time | verifyTime |

---

## 十、部署说明

### 10.1 服务器要求
- CPU: 2核+
- 内存: 4GB+
- 系统: Windows Server 2019 / Linux
- 带宽: 5Mbps+

### 10.2 部署架构
```
                    ┌─────────────────┐
                    │   轻量应用服务器  │
                    │   (腾讯云/阿里云) │
                    ├─────────────────┤
                    │  Nginx :80/443  │
                    ├─────────────────┤
                    │  admin-web :8080│
                    │  admin-api :3000│
                    │  user-api :3001 │
                    ├─────────────────┤
                    │    MySQL :3306  │
                    └─────────────────┘
```

### 10.3 小程序部署
- 使用微信云开发可免域名配置
- 或配置反向代理到用户端API

---

*文档版本: 1.0*
*最后更新: 2026-03-27*
