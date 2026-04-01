/**
 * 数据库配置文件
 * 🔐 L4修复：禁止硬编码密码
 */

// 生产环境必须配置数据库密码
if (process.env.NODE_ENV === 'production') {
  if (!process.env.DB_PASSWORD) {
    console.error('❌ FATAL: DB_PASSWORD environment variable is required in production');
    process.exit(1);
  }
  if (process.env.DB_PASSWORD.length < 8) {
    console.error('❌ FATAL: DB_PASSWORD must be at least 8 characters');
    process.exit(1);
  }
}

// 数据库配置
const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  port: parseInt(process.env.DB_PORT) || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || (process.env.NODE_ENV === 'production' ? '' : 'root'),
  database: process.env.DB_NAME || 'tourist_db',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  charset: 'utf8mb4',

  // 🔐 安全配置
  supportBigNumbers: true,
  bigNumberStrings: true,
  dateStrings: false,
  timezone: '+08:00',

  // 🔐 连接超时配置
  connectTimeout: 10000,  // 10秒连接超时
  acquireTimeout: 10000   // 10秒获取连接超时
};

module.exports = dbConfig;
