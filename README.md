# 微信小程序智慧旅游综合服务平台 - 管理后台

一个功能完善的旅游App管理后台系统，包含前端和后端服务。

## 项目结构

```
tourist-admin/
├── admin-web/           # 前端项目（Vue.js + Element UI）
│   ├── src/
│   │   ├── views/      # 页面组件
│   │   ├── router/     # 路由配置
│   │   ├── App.vue     # 根组件
│   │   └── main.js     # 入口文件
│   ├── package.json
│   └── vue.config.js
│
└── admin-server/       # 后端API服务（Node.js + Express）
    ├── src/
    │   ├── routes/     # 路由
    │   ├── middleware/ # 中间件
    │   └── app.js       # 入口文件
    └── package.json
```

## 功能模块

### 前端功能
- **数据概览** - 统计面板、销售趋势、订单分布、热门排行、待办事项
- **景点管理** - 景点列表、添加、编辑、删除、上下架、评分
- **酒店管理** - 酒店列表、添加、编辑、删除、星级、设施
- **餐饮管理** - 餐厅列表、添加、编辑、删除、菜系
- **订单管理** - 订单列表、查看详情、确认、退款、筛选
- **用户管理** - 用户列表、状态管理、余额
- **优惠券管理** - 优惠券列表、添加、编辑、删除、发放
- **数据报表** - 订单报表、用户报表、景点报表、营收报表、Excel导出
- **通知公告** - 公告列表、发布、撤回、查看
- **角色管理** - 角色列表、添加、编辑、删除、权限分配
- **菜单管理** - 菜单树、添加、编辑、删除
- **操作日志** - 日志查询、筛选、导出
- **系统设置** - 系统配置

### 后端API
- RESTful API设计
- JWT认证 + 权限中间件
- 完整的CRUD接口
- 数据统计分析
- CSV报表导出

## 技术栈

### 前端
- Vue.js 3
- Vue Router
- Element Plus
- ECharts
- Axios

### 后端
- Node.js
- Express
- JWT
- bcryptjs

## 快速开始

### 前端启动

```bash
cd admin-web
npm install
npm run serve
```

访问 http://localhost:8080

### 后端启动

```bash
cd admin-server
npm install
npm start
```

服务运行在 http://localhost:3000

## 默认账号

- 用户名：admin
- 密码：admin123

## API接口

### 认证
- POST /api/auth/login - 登录
- POST /api/auth/logout - 退出
- GET /api/auth/profile - 获取用户信息

### 数据概览
- GET /api/dashboard/stats - 统计数据
- GET /api/dashboard/trend - 趋势数据
- GET /api/dashboard/distribution - 分布数据
- GET /api/dashboard/hot-spots - 热门景点
- GET /api/dashboard/recent-orders - 最新订单

### 景点管理
- GET /api/attractions - 景点列表
- GET /api/attractions/:id - 景点详情
- POST /api/attractions - 添加景点
- PUT /api/attractions/:id - 更新景点
- DELETE /api/attractions/:id - 删除景点

### 酒店管理
- GET /api/hotels - 酒店列表
- GET /api/hotels/:id - 酒店详情
- POST /api/hotels - 添加酒店
- PUT /api/hotels/:id - 更新酒店
- DELETE /api/hotels/:id - 删除酒店

### 餐饮管理
- GET /api/restaurants - 餐厅列表
- GET /api/restaurants/:id - 餐厅详情
- POST /api/restaurants - 添加餐厅
- PUT /api/restaurants/:id - 更新餐厅
- DELETE /api/restaurants/:id - 删除餐厅

### 订单管理
- GET /api/orders - 订单列表
- GET /api/orders/:id - 订单详情
- PUT /api/orders/:id/confirm - 确认订单
- PUT /api/orders/:id/refund - 退款
- DELETE /api/orders/:id - 删除订单

### 用户管理
- GET /api/users - 用户列表
- GET /api/users/:id - 用户详情
- PUT /api/users/:id/status - 更新用户状态
- DELETE /api/users/:id - 删除用户

### 优惠券管理
- GET /api/coupons - 优惠券列表
- GET /api/coupons/:id - 优惠券详情
- POST /api/coupons - 添加优惠券
- PUT /api/coupons/:id - 更新优惠券
- DELETE /api/coupons/:id - 删除优惠券

### 数据导出
- GET /api/export/orders - 导出订单报表
- GET /api/export/users - 导出用户报表
- GET /api/export/revenue - 导出营收报表

## 许可证

MIT License
