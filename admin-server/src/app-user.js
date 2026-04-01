/**
 * 小程序用户端 API 服务 (端口 3001)
 * 智慧旅游项目
 */

const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const path = require('path');
const db = require('./db/database');
const testConnection = db.testConnection || (async () => true);
const initTables = db.initTables || (async () => {});
const seedData = db.seedData || (async () => {});
const userApiRoutes = require('./routes/user-api');

const app = express();
const PORT = 3001;
const HOST = '0.0.0.0';

// 中间件
app.use(cors());
app.use(bodyParser.json({ limit: '10mb' }));
app.use(bodyParser.urlencoded({ extended: true, limit: '10mb' }));

// 静态资源
app.use('/assets/images', express.static(path.join(__dirname, '../../tourist-app/src/assets/images')));
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

// 请求日志
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// =============================================
// API 路由
// =============================================

// 用户端完整API (/api/user/*, /api/tickets/*, /api/hotels/*, /api/restaurants/*, /api/orders/*, /api/verify/*, /api/home/*)
app.use('/api', userApiRoutes);

// 健康检查
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString(), service: 'user-api' });
});

// 404
app.use((req, res) => {
  res.status(404).json({ code: 404, message: '接口不存在', data: null });
});

// 统一错误处理
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ code: 500, message: '服务器内部错误', data: null });
});

// =============================================
// 启动服务
// =============================================
async function startServer() {
  console.log('🔄 正在初始化数据库...');

  const connected = await testConnection();
  if (!connected) {
    console.log('\n⚠️  数据库连接失败，将使用内存模式运行');
    console.log('请确保:');
    console.log('1. MySQL服务已启动');
    console.log('2. 用户名密码配置正确\n');
  } else {
    console.log('✅ 数据库连接成功!');
    await initTables();
    await seedData();
  }

  app.listen(PORT, HOST, () => {
    console.log(`\n✅ 小程序API服务运行在 http://${HOST}:${PORT}`);
    console.log(`✅ 健康检查: http://${HOST}:${PORT}/api/health`);
    console.log('\n📱 可用接口列表:');
    console.log('--- 用户系统 ---');
    console.log('   POST /api/user/register   - 用户注册');
    console.log('   POST /api/user/login      - 用户登录');
    console.log('   GET  /api/user/profile    - 获取用户信息');
    console.log('   PUT  /api/user/profile    - 更新用户信息');
    console.log('--- 景点门票 ---');
    console.log('   GET  /api/tickets/list           - 景点列表');
    console.log('   GET  /api/tickets/hot           - 热门景点');
    console.log('   GET  /api/tickets/:id           - 景点详情');
    console.log('   GET  /api/tickets/:id/ticket-types - 票种列表');
    console.log('--- 酒店预订 ---');
    console.log('   GET  /api/hotels/list       - 酒店列表');
    console.log('   GET  /api/hotels/hot        - 热门酒店');
    console.log('   GET  /api/hotels/:id        - 酒店详情');
    console.log('   GET  /api/hotels/:id/rooms  - 房型列表');
    console.log('--- 餐饮 ---');
    console.log('   GET  /api/restaurants/list  - 餐厅列表');
    console.log('   GET  /api/restaurants/hot   - 热门餐厅');
    console.log('   GET  /api/restaurants/:id  - 餐厅详情+菜单');
    console.log('--- 订单系统 ---');
    console.log('   POST /api/orders/create     - 创建订单');
    console.log('   GET  /api/orders/list       - 订单列表');
    console.log('   GET  /api/orders/:id        - 订单详情');
    console.log('   PUT  /api/orders/:id/cancel - 取消订单');
    console.log('   POST /api/orders/:id/pay    - 模拟支付');
    console.log('--- 核销接口 ---');
    console.log('   POST /api/verify/code       - 核销码验证');
    console.log('   POST /api/verify/execute    - 执行核销');
    console.log('--- 首页数据 ---');
    console.log('   GET  /api/home/data         - 首页综合数据');
    console.log('   GET  /api/coupons/available - 可用优惠券\n');
  });
}

startServer();

module.exports = app;
