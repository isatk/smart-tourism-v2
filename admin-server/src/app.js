const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const path = require('path');
const rateLimit = require('express-rate-limit');

const authRoutes = require('./routes/auth');
const attractionRoutes = require('./routes/attractions');
const hotelRoutes = require('./routes/hotels');
const restaurantRoutes = require('./routes/restaurants');
const orderRoutes = require('./routes/orders');
const userRoutes = require('./routes/users');
const couponRoutes = require('./routes/coupons');
const dashboardRoutes = require('./routes/dashboard');
const exportRoutes = require('./routes/export');
const uploadRoutes = require('./routes/upload');
const bannerRoutes = require('./routes/banners');
const hotItemsRoutes = require('./routes/hotItems');
const verifyRoutes = require('./routes/verify');
const businessRoutes = require('./routes/business');
const attractionTicketRoutes = require('./routes/attraction-tickets');
const distributionRoutes = require('./routes/distribution');
const knowledgeRoutes = require('./routes/knowledge');
const faqRoutes = require('./routes/faq');
const userGuideRoutes = require('./routes/userGuide');
const guideRoutesRoutes = require('./routes/guideRoutes');
const audioGuideRoutes = require('./routes/audioGuide');
const locationRoutes = require('./routes/location');
const recommendRoutes = require('./routes/recommend');
const noticeRoutes = require('./routes/notice');
const messageRoutes = require('./routes/message');
const aiChatRoutes = require('./routes/ai-chat');
const tripstarRoutes = require('./routes/tripstar');
const { aiRecommendFallback } = require('./middleware/ai-error-handler');
const { requestLogger } = require('./middleware/requestLogger');
const { securityMiddleware } = require('./middleware/security');

const app = express();
const PORT = process.env.PORT || 3000;

// ==================== 安全响应头（Helmet） ====================

// 🔐 L5修复：全面的安全响应头
app.use((req, res, next) => {
  // 内容安全策略（CSP）
  res.set({
    // 防止点击劫持
    'X-Frame-Options': 'SAMEORIGIN',

    // 防止XSS攻击
    'X-XSS-Protection': '1; mode=block',

    // 防止 MIME 类型嗅探
    'X-Content-Type-Options': 'nosniff',

    // 强制使用 HTTPS（生产环境）
    ...(process.env.NODE_ENV === 'production' ? {
      'Strict-Transport-Security': 'max-age=31536000; includeSubDomains; preload'
    } : {}),

    // 禁用搜索引擎索引（可选）
    ...(process.env.NO_INDEX === 'true' ? {
      'X-Robots-Tag': 'noindex, nofollow'
    } : {}),

    // 内容类型
    'Content-Type': 'application/json; charset=utf-8',

    // 缓存控制
    'Cache-Control': 'no-store, no-cache, must-revalidate, proxy-revalidate',
    'Pragma': 'no-cache',
    'Expires': '0',
    'Surrogate-Control': 'no-store'
  });

  next();
});

// CORS配置 - 仅允许指定域名
const allowedOrigins = process.env.ALLOWED_ORIGINS
  ? process.env.ALLOWED_ORIGINS.split(',')
  : ['http://localhost:8080', 'http://localhost:3000'];
app.use(cors({
  origin: (origin, callback) => {
    // 允许没有origin的请求（如Postman直接测试）
    if (!origin || allowedOrigins.includes(origin)) {
      callback(null, true);
    } else {
      callback(new Error('不允许的域名访问'));
    }
  },
  credentials: true
}));

// 速率限制 - 防止暴力破解
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15分钟
  max: 10, // 最多10次尝试
  message: { code: 429, message: '请求过于频繁，请稍后再试' }
});

const apiLimiter = rateLimit({
  windowMs: 1 * 60 * 1000, // 1分钟
  max: 100, // 最多100次请求
  message: { code: 429, message: '请求过于频繁' }
});

// 应用速率限制
app.use('/api/auth/login', authLimiter);
app.use('/api/', apiLimiter);
app.use(bodyParser.json({ limit: '10mb' }));
app.use(bodyParser.urlencoded({ extended: true, limit: '10mb' }));

app.use('/uploads', express.static(path.join(__dirname, '../uploads')));
// 将 /assets/images 映射到 uploads/images 目录
app.use('/assets/images', express.static(path.join(__dirname, '../uploads/images')));

// 🔐 L3修复：请求日志中间件
app.use(requestLogger);

// 旧日志中间件（兼容）
app.use((req, res, next) => {
  if (process.env.NODE_ENV !== 'production') {
    console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  }
  next();
});

// 🔐 Issue 1 Fix: 全局应用XSS过滤和敏感字段过滤中间件
app.use(securityMiddleware);

app.use('/api/auth', authRoutes);
app.use('/api/attractions', attractionRoutes);
app.use('/api/hotels', hotelRoutes);
app.use('/api/restaurants', restaurantRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/users', userRoutes);
app.use('/api/coupons', couponRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/export', exportRoutes);
app.use('/api/upload', uploadRoutes);
app.use('/api/banners', bannerRoutes);
app.use('/api/hot-items', hotItemsRoutes);
app.use('/api/verify', verifyRoutes);
app.use('/api/business', businessRoutes);
app.use('/api/attraction-tickets', attractionTicketRoutes);
app.use('/api/distribution', distributionRoutes);
app.use('/api/knowledge', knowledgeRoutes);
app.use('/api/faq', faqRoutes);
app.use('/api/guide/routes', guideRoutesRoutes);
app.use('/api/guide', userGuideRoutes);
app.use('/api/audio-guide', audioGuideRoutes);
app.use('/api/location', locationRoutes);
app.use('/api/recommend', aiRecommendFallback, recommendRoutes);
app.use('/api/notice', noticeRoutes);
app.use('/api/message', messageRoutes);
app.use('/api/ai', aiChatRoutes);
app.use('/api/tripstar', tripstarRoutes);

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ 
    code: 500, 
    message: '服务器内部错误',
    error: err.message 
  });
});

app.use((req, res) => {
  res.status(404).json({ 
    code: 404, 
    message: '接口不存在' 
  });
});

app.listen(PORT, () => {
  console.log(`服务器运行在 http://localhost:${PORT}`);
  console.log(`API文档: http://localhost:${PORT}/api/health`);
});

module.exports = app;
