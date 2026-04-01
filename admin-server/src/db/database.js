/**
 * 数据库连接模块
 * 🔐 已修复：参数化查询，防止SQL注入
 */

const mysql = require('mysql2/promise');

// ==================== 配置 ====================

// 数据库配置
const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'tourist_db',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  // 🔐 安全配置
  supportBigNumbers: true,
  bigNumberStrings: true,
  // 时间戳处理
  dateStrings: false,
  timezone: '+08:00'
};

// ==================== 连接池 ====================

let pool = null;

/**
 * 获取数据库连接池
 */
function getPool() {
  if (!pool) {
    // 🔐 生产环境验证配置
    if (process.env.NODE_ENV === 'production') {
      if (!process.env.DB_PASSWORD) {
        console.error('❌ FATAL: DB_PASSWORD environment variable is required');
        process.exit(1);
      }
    }

    pool = mysql.createPool(dbConfig);

    // 连接池错误处理
    pool.on('connection', (connection) => {
      console.log('🔗 新数据库连接:', connection.threadId);
    });
  }
  return pool;
}

// ==================== 查询执行 ====================

/**
 * 执行SQL查询（参数化查询，防止SQL注入）
 * 🔐 关键安全：所有用户输入必须使用参数化查询
 *
 * @param {string} sql - SQL语句，使用 ? 作为参数占位符
 * @param {Array} params - 参数数组
 * @returns {Promise<Array>} 查询结果
 */
async function query(sql, params = []) {
  // 🔐 安全检查：确保sql不包含危险的字符串拼接
  if (containsSqlInjection(sql)) {
    console.error('❌ SQL注入风险检测:', sql.substring(0, 50));
    throw new Error('Invalid SQL query detected');
  }

  // 🔐 参数验证：确保参数是数组且不包含恶意内容
  if (!Array.isArray(params)) {
    params = [params];
  }

  // 🔐 参数消毒：过滤危险字符
  params = params.map(p => sanitizeParam(p));

  try {
    const [rows] = await getPool().query(sql, params);
    return rows;
  } catch (error) {
    console.error('❌ 数据库查询失败:', error.message);
    throw error;
  }
}

/**
 * 🔐 SQL注入检测
 */
function containsSqlInjection(sql) {
  if (!sql || typeof sql !== 'string') return true;

  const dangerous = [
    /;\s*drop\s+/i,
    /;\s*delete\s+/i,
    /;\s*truncate\s+/i,
    /;\s*alter\s+/i,
    /;\s*create\s+/i,
    /;\s*grant\s+/i,
    /;\s*revoke\s+/i,
    /union\s+select/i,
    /into\s+outfile/i,
    /into\s+dumpfile/i,
    /load_file/i,
    /benchmark\s*\(/i,
    /sleep\s*\(/i,
    /等待\s*\(/i  // sleep的 中文
  ];

  return dangerous.some(pattern => pattern.test(sql));
}

/**
 * 🔐 参数消毒
 */
function sanitizeParam(param) {
  if (param === null || param === undefined) {
    return param;
  }

  if (typeof param === 'string') {
    // 移除潜在的XSS和SQL注入字符
    return param
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#x27;')
      .replace(/\//g, '&#x2F;')
      .replace(/\\/g, '&#x5C;')
      .replace(/;/g, '')
      .replace(/--/g, '')
      .replace(/\*/g, '')
      .replace(/~/g, '');
  }

  if (typeof param === 'number') {
    // 验证数字
    if (!Number.isFinite(param)) {
      console.warn('⚠️ 非数字参数:', param);
      return 0;
    }
    return param;
  }

  return param;
}

/**
 * 🔐 LIKE查询特殊字符转义
 */
function escapeLikePattern(str) {
  if (typeof str !== 'string') return str;
  return str
    .replace(/\\/g, '\\\\')
    .replace(/%/g, '\\%')
    .replace(/_/g, '\\_');
}

/**
 * 测试数据库连接
 */
async function testConnection() {
  try {
    const [rows] = await getPool().query('SELECT 1 as test');
    console.log('✅ 数据库连接成功');
    return true;
  } catch (error) {
    console.error('❌ 数据库连接失败:', error.message);
    return false;
  }
}

/**
 * 关闭连接池
 */
async function closePool() {
  if (pool) {
    await pool.end();
    pool = null;
    console.log('🔌 数据库连接池已关闭');
  }
}

module.exports = {
  query,
  testConnection,
  closePool,
  escapeLikePattern,
  getPool
};
