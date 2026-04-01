# 智慧旅游项目 - 快速启动指南

## 项目组成

```
tourist-project/
├── tourist-app/          # 微信小程序（用户端）
├── tourist-admin/        # 管理后台
│   ├── admin-web/       # Vue.js 前端
│   └── admin-server/   # Node.js 后端 API
└── 文档/
    ├── API-DOC.md       # 小程序API对接文档
    └── DATABASE.md      # 数据库设计文档
```

## 启动步骤

### 1. 启动后端API服务（管理后台）

```bash
cd tourist-admin/admin-server

# 安装依赖
npm install

# 启动管理端API (端口3000)
npm start

# 或启动用户端API (端口3001) - 供小程序调用
npm run start:user
```

### 2. 启动管理后台前端

```bash
cd tourist-admin/admin-web

# 安装依赖
npm install

# 启动开发服务器
npm run serve

# 访问 http://localhost:8080
```

### 3. 启动微信小程序

1. 打开微信开发者工具
2. 导入项目：`tourist-app/src` 目录
3. 修改 `src/services/api.js` 中的接口地址：
   ```javascript
   this.baseUrl = 'http://localhost:3001/api';
   ```
4. 点击"编译"运行

## 接口调用示例

### 小程序调用景点列表

```javascript
// src/pages/index/index.js
const { attractionApi } = require('../../services/api.js');

Page({
  data: {
    attractions: []
  },
  
  onLoad() {
    this.loadAttractions();
  },
  
  loadAttractions() {
    wx.showLoading({ title: '加载中...' });
    
    wx.request({
      url: 'http://localhost:3001/api/attractions',
      method: 'GET',
      success: (res) => {
        if (res.data.code === 0) {
          this.setData({
            attractions: res.data.data.list
          });
        }
      },
      complete: () => {
        wx.hideLoading();
      }
    });
  }
});
```

### 使用封装后的API

```javascript
const { attractionApi, orderApi } = require('../../services/api.js');

// 获取景点列表
attractionApi.list({ page: 1, pageSize: 10 })
  .then(data => {
    console.log(data.list);
  });

// 创建订单
orderApi.create({
  type: 'attraction',
  itemId: 1,
  itemName: '故宫博物院',
  quantity: 2,
  amount: 120,
  visitDate: '2026-04-01',
  contactName: '张三',
  contactPhone: '13800138000'
}).then(order => {
  console.log('订单创建成功', order);
});
```

## API接口列表

### 用户端API (端口3001)

| 接口 | 方法 | 说明 |
|------|------|------|
| `/api/auth/login` | POST | 用户登录 |
| `/api/auth/profile` | GET | 获取用户信息 |
| `/api/attractions` | GET | 景点列表 |
| `/api/attractions/:id` | GET | 景点详情 |
| `/api/hotels` | GET | 酒店列表 |
| `/api/hotels/:id` | GET | 酒店详情 |
| `/api/restaurants` | GET | 餐厅列表 |
| `/api/restaurants/:id` | GET | 餐厅详情 |
| `/api/orders` | POST | 创建订单 |
| `/api/orders` | GET | 订单列表 |
| `/api/trips` | GET | 行程列表 |
| `/api/trips` | POST | 创建行程 |
| `/api/coupons` | GET | 优惠券列表 |
| `/api/favorites` | GET | 收藏列表 |
| `/api/home/data` | GET | 首页数据 |

### 管理端API (端口3000)

| 接口 | 方法 | 说明 |
|------|------|------|
| `/api/auth/login` | POST | 管理员登录 |
| `/api/dashboard/*` | - | 数据统计接口 |
| `/api/attractions/*` | - | 景点管理 |
| `/api/hotels/*` | - | 酒店管理 |
| `/api/restaurants/*` | - | 餐饮管理 |
| `/api/orders/*` | - | 订单管理 |
| `/api/users/*` | - | 用户管理 |
| `/api/coupons/*` | - | 优惠券管理 |
| `/api/roles/*` | - | 角色权限管理 |
| `/api/export/*` | - | 数据导出 |

## 默认账号

### 管理后台
- 地址：http://localhost:8080
- 账号：admin
- 密码：admin123

### 小程序用户端
- 手机号：13800000000（任意手机号登录）
- 验证码：任意4位数字

## 目录结构说明

### 小程序端
```
tourist-app/
└── src/
    ├── app.js           # 应用入口
    ├── app.json         # 应用配置
    ├── app.wxss        # 全局样式
    ├── pages/          # 页面目录
    ├── services/       # API服务
    │   └── api.js     # API封装
    ├── utils/          # 工具函数
    └── assets/        # 静态资源
```

### 后端
```
admin-server/
└── src/
    ├── app.js         # 管理端API入口
    ├── app-user.js    # 用户端API入口
    ├── routes/        # 路由
    └── middleware/    # 中间件
```

## 常见问题

### 1. 小程序请求失败
- 检查接口地址是否正确
- 检查是否在微信公众平台配置了合法域名
- 开发阶段可勾选"不校验合法域名"

### 2. CORS跨域错误
- 确保后端服务已启动
- 检查CORS配置中的origin

### 3. 数据库连接
- 当前使用内存数据，重启后会重置
- 生产环境需要配置MySQL数据库
