const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

// ==================== JWT配置安全检查 ====================

// 🔐 JWT密钥必须从环境变量读取
let JWT_SECRET = process.env.JWT_SECRET;

// JWT过期时间配置
// 🔐 L2修复：生产环境Token有效期缩短为2小时，降低泄露风险
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || (process.env.NODE_ENV === 'production' ? '2h' : '24h');

// Token刷新阈值（提前1小时刷新）
const TOKEN_REFRESH_THRESHOLD = 60 * 60; // 1小时

// 生产环境必须配置JWT_SECRET
if (process.env.NODE_ENV === 'production') {
  if (!JWT_SECRET) {
    console.error('❌ FATAL: JWT_SECRET environment variable is required in production');
    process.exit(1);
  }
  if (JWT_SECRET.length < 32) {
    console.error('❌ FATAL: JWT_SECRET must be at least 32 characters');
    process.exit(1);
  }
  // 检查是否包含常见弱密码
  const weakPatterns = ['secret', 'password', '123456', 'admin', 'jwt', 'key', 'token'];
  const isWeak = weakPatterns.some(pattern =>
    JWT_SECRET.toLowerCase().includes(pattern)
  );
  if (isWeak) {
    console.error('❌ FATAL: JWT_SECRET contains common weak words');
    process.exit(1);
  }
} else {
  // 开发环境允许使用默认值，但会警告
  if (!JWT_SECRET) {
    console.warn('⚠️ WARNING: Using default JWT_SECRET in development only');
    JWT_SECRET = 'dev_only_fallback_change_in_production';
  }
}

// ==================== 管理员账户配置 ====================

// 🔐 生产环境应从数据库读取，此处仅用于演示
const mockUsers = [
  {
    id: 1,
    username: 'admin',
    // 🔐 密码强度：实际生产环境应使用更复杂的密码并定期更换
    password: bcrypt.hashSync(process.env.ADMIN_PASSWORD || 'admin123', 12), // rounds从10增加到12
    email: 'admin@example.com',
    role: 'admin'
  }
];

// ==================== Token生成与验证 ====================

/**
 * 生成JWT Token
 * @param {Object} user - 用户对象 { id, username, role }
 * @returns {string} JWT Token
 */
function generateToken(user) {
  if (!JWT_SECRET) {
    throw new Error('JWT_SECRET is not configured');
  }

  const payload = {
    id: user.id,
    username: user.username,
    role: user.role,
    // 添加发布时间戳
    iat: Math.floor(Date.now() / 1000)
  };

  return jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });
}

/**
 * 验证JWT Token
 * @param {string} token - JWT Token
 * @returns {Object|null} 解码后的用户信息，失败返回null
 */
function verifyToken(token) {
  try {
    return jwt.verify(token, JWT_SECRET);
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      console.warn('Token已过期:', error.message);
    } else if (error.name === 'JsonWebTokenError') {
      console.warn('Token无效:', error.message);
    }
    return null;
  }
}

// ==================== 认证中间件 ====================

/**
 * 认证中间件 - 验证用户登录状态
 * 使用方式: router.use(authMiddleware)
 */
function authMiddleware(req, res, next) {
  // 获取Token
  const authHeader = req.headers.authorization;

  if (!authHeader) {
    return res.status(401).json({
      code: 401,
      message: '未登录，请先登录'
    });
  }

  // 提取Token（支持 "Bearer xxx" 格式）
  let token = authHeader;
  if (authHeader.startsWith('Bearer ')) {
    token = authHeader.substring(7);
  }

  if (!token) {
    return res.status(401).json({
      code: 401,
      message: 'Token格式错误'
    });
  }

  // 验证Token
  const decoded = verifyToken(token);

  if (!decoded) {
    return res.status(401).json({
      code: 401,
      message: '登录已过期，请重新登录'
    });
  }

  // 将用户信息附加到请求对象
  req.user = {
    id: decoded.id,
    username: decoded.username,
    role: decoded.role,
    iat: decoded.iat
  };

  next();
}

/**
 * 角色验证中间件
 * 使用方式: router.get('/admin', authMiddleware, requireRole(['admin']))
 *
 * @param {string[]} allowedRoles - 允许的角色数组
 */
function requireRole(allowedRoles) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({
        code: 401,
        message: '未登录'
      });
    }

    if (!allowedRoles.includes(req.user.role)) {
      console.warn(`⚠️ 权限不足: 用户${req.user.username}(${req.user.role})尝试访问${req.path}`);
      return res.status(403).json({
        code: 403,
        message: '权限不足，无法访问此资源'
      });
    }

    next();
  };
}

/**
 * 记录敏感操作日志
 * 使用方式: 在需要审计的路由中使用
 */
function logSensitiveOperation(req, operation, details = {}) {
  const logEntry = {
    timestamp: new Date().toISOString(),
    operation,
    userId: req.user?.id,
    username: req.user?.username,
    ip: req.ip || req.connection?.remoteAddress,
    path: req.path,
    method: req.method,
    userAgent: req.headers['user-agent'],
    requestId: req.headers['x-request-id'],
    ...details
  };

  // 生产环境应写入日志文件或数据库
  if (process.env.NODE_ENV === 'production') {
    // 🔐 L3修复：完整的操作审计日志
    console.log('[SECURITY]', JSON.stringify(logEntry));
  }
}

/**
 * 🔐 检查Token是否需要刷新（快过期时自动刷新）
 */
function shouldRefreshToken(decoded) {
  if (!decoded || !decoded.exp) return false;

  const now = Math.floor(Date.now() / 1000);
  const timeLeft = decoded.exp - now;

  // 剩余时间小于阈值时刷新
  return timeLeft < TOKEN_REFRESH_THRESHOLD && timeLeft > 0;
}

module.exports = {
  generateToken,
  verifyToken,
  authMiddleware,
  requireRole,
  logSensitiveOperation,
  shouldRefreshToken,
  mockUsers,
  JWT_SECRET
};
