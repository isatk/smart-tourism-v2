/**
 * 请求日志中间件
 * 🔐 L3修复：完整的操作日志审计
 */

const crypto = require('crypto');

// 生成请求ID
function generateRequestId() {
  return `req_${Date.now()}_${crypto.randomBytes(6).toString('hex')}`;
}

// 请求日志中间件
function requestLogger(req, res, next) {
  // 生成唯一请求ID
  const requestId = req.headers['x-request-id'] || generateRequestId();
  req.requestId = requestId;
  res.setHeader('X-Request-Id', requestId);

  // 记录请求开始时间
  const startTime = Date.now();

  // 记录请求
  const requestLog = {
    requestId,
    timestamp: new Date().toISOString(),
    method: req.method,
    path: req.path,
    query: req.query,
    ip: req.ip || req.connection?.remoteAddress,
    userAgent: req.headers['user-agent'],
    userId: req.user?.id,
    username: req.user?.username
  };

  // 开发环境打印完整日志
  if (process.env.NODE_ENV !== 'production') {
    console.log(`[${requestId}] --> ${req.method} ${req.path}`, {
      query: req.query,
      user: req.user?.username
    });
  }

  // 响应完成时的日志
  res.on('finish', () => {
    const duration = Date.now() - startTime;

    const responseLog = {
      requestId,
      timestamp: new Date().toISOString(),
      method: req.method,
      path: req.path,
      statusCode: res.statusCode,
      duration: `${duration}ms`,
      userId: req.user?.id,
      username: req.user?.username,
      ip: req.ip
    };

    // 生产环境只记录关键信息
    if (process.env.NODE_ENV === 'production') {
      // 只记录错误或慢请求
      if (res.statusCode >= 400 || duration > 3000) {
        console.log('[ACCESS]', JSON.stringify(responseLog));
      }
    } else {
      console.log(`[${requestId}] <-- ${req.method} ${req.path} ${res.statusCode} ${duration}ms`);
    }

    // 记录敏感操作到审计日志
    if (isSensitiveOperation(req.method, req.path)) {
      logToAudit({
        ...responseLog,
        action: getActionName(req.method, req.path),
        resource: getResourceName(req.path),
        result: res.statusCode < 400 ? 'success' : 'fail'
      });
    }
  });

  next();
}

// 判断是否为敏感操作
function isSensitiveOperation(method, path) {
  const sensitivePatterns = [
    { method: 'POST', path: /\/login$/ },
    { method: 'POST', path: /\/logout$/ },
    { method: 'POST', path: /\/password/ },
    { method: 'POST', path: /\/refund/ },
    { method: 'DELETE', path: /\/orders\/\d+/ },
    { method: 'PUT', path: /\/orders\/\d+\/cancel/ },
    { method: 'POST', path: /\/verify/ },
    { method: 'POST', path: /\/upload/ },
    { method: 'POST', path: /\/admin/ },
    { method: 'DELETE', path: /\/users/ },
    { method: 'PUT', path: /\/users\/\d+/ }
  ];

  return sensitivePatterns.some(pattern =>
    pattern.method === method && pattern.path.test(path)
  );
}

// 获取操作名称
function getActionName(method, path) {
  const actionMap = {
    'POST-/login': '用户登录',
    'POST-/logout': '用户登出',
    'POST-/password': '修改密码',
    'POST-/refund': '申请退款',
    'DELETE-/orders': '删除订单',
    'PUT-/orders/.*/cancel': '取消订单',
    'POST-/verify': '核销操作',
    'POST-/upload': '文件上传',
    'POST-/admin': '管理员操作',
    'DELETE-/users': '删除用户',
    'PUT-/users': '修改用户'
  };

  const key = `${method}-${path.replace(/\/\d+/g, '/:id')}`;
  return actionMap[key] || `${method} ${path}`;
}

// 获取资源名称
function getResourceName(path) {
  const resourceMap = {
    '/orders': '订单',
    '/users': '用户',
    '/verify': '核销',
    '/upload': '文件',
    '/admin': '管理员'
  };

  for (const [key, value] of Object.entries(resourceMap)) {
    if (path.includes(key)) return value;
  }
  return '未知';
}

// 审计日志输出
function logToAudit(log) {
  // 生产环境写入文件
  if (process.env.NODE_ENV === 'production') {
    console.log('[AUDIT]', JSON.stringify({
      ...log,
      type: 'security_audit',
      server: process.env.SERVER_NAME || 'unknown'
    }));
  }
}

module.exports = {
  requestLogger,
  generateRequestId
};
