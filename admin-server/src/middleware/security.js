/**
 * XSS防护中间件
 * 🔐 防止跨站脚本攻击(XSS)
 */

const xss = require('xss');

// ==================== XSS过滤配置 ====================

// 信任的标签白名单
const WHITE_LIST_TAGS = [];

// 允许的标签属性
const WHITE_LIST_ATTRS = ['id', 'class', 'src', 'href', 'alt', 'title'];

// XSS过滤选项
const xssOptions = {
  whiteList: {
    // 只允许非常有限的HTML标签
    img: ['src', 'alt', 'title', 'width', 'height'],
    a: ['href', 'title', 'target'],
    span: ['class'],
    div: ['class'],
    p: ['class'],
    br: [],
    strong: [],
    b: [],
    em: [],
    i: [],
    u: [],
    s: []
  },
  onTag: function (tag, html, options) {
    // 只允许白名单中的标签
    if (WHITE_LIST_TAGS.includes(tag)) {
      return html;
    }
    // 其他标签返回转义后的文本
    return html.replace(/<[^>]*>/g, '');
  },
  onTagAttr: function (tag, name, value, options) {
    // 只允许白名单中的属性
    if (WHITE_LIST_ATTRS.includes(name)) {
      return `${name}="${value}"`;
    }
    return '';
  },
  onIgnoreTag: function (tag, html, options) {
    // 移除所有非白名单标签，但保留内容
    return html;
  },
  onIgnoreTagAttr: function (tag, name, value, options) {
    // 移除所有非白名单属性
    return '';
  }
};

// XSS过滤器实例
const xssFilter = new xss.FilterXSS(xssOptions);

/**
 * 🔐 对字符串进行XSS过滤
 */
function escapeHtml(str) {
  if (str === null || str === undefined) return str;
  if (typeof str !== 'string') return str;
  return xssFilter.process(str);
}

/**
 * 🔐 对对象进行深度XSS过滤
 */
function escapeObject(obj, fields = []) {
  if (!obj || typeof obj !== 'object') return obj;

  const result = Array.isArray(obj) ? [...obj] : { ...obj };

  for (const key of Object.keys(result)) {
    if (fields.length > 0 && !fields.includes(key)) {
      continue;
    }

    const value = result[key];

    if (typeof value === 'string') {
      result[key] = escapeHtml(value);
    } else if (typeof value === 'object' && value !== null) {
      result[key] = escapeObject(value, fields);
    }
  }

  return result;
}

/**
 * 🔐 敏感字段过滤（不转义，直接移除）
 * 🔐 Issue 3 Fix: 添加银行卡号等敏感字段
 */
function filterSensitiveFields(obj, sensitiveFields = [
  'password', 'pwd', 'secret', 'key', 'openid', 'unionid',
  'bankcard', 'bank_card', 'bankno', 'bank_no', 'cardno', 'card_no',
  'idcard', 'id_card', 'identity', 'identity_no', 'ssn',
  'paypwd', 'pay_password', 'pay_key', 'mchkey', 'mchkey'
]) {
  if (!obj || typeof obj !== 'object') return obj;

  const result = Array.isArray(obj) ? [...obj] : { ...obj };

  for (const key of Object.keys(result)) {
    if (sensitiveFields.some(f => key.toLowerCase().includes(f.toLowerCase()))) {
      // 🔐 敏感字段直接移除或脱敏
      if (key.toLowerCase().includes('password')) {
        result[key] = '***';
      } else {
        delete result[key];
      }
    } else if (typeof result[key] === 'object' && result[key] !== null) {
      result[key] = filterSensitiveFields(result[key], sensitiveFields);
    }
  }

  return result;
}

/**
 * 🔐 API响应包装器 - 自动过滤敏感字段
 */
function safeResponse(data, options = {}) {
  const {
    escapeFields = [],      // 需要XSS转义的字段
    sensitiveFields = true, // 是否过滤敏感字段
    maskFields = ['phone', 'idCard', 'bankCard'] // 需要脱敏的字段
  } = options;

  let result = data;

  // 过滤敏感字段
  if (sensitiveFields) {
    result = filterSensitiveFields(result);
  }

  // XSS转义
  if (escapeFields.length > 0) {
    result = escapeObject(result, escapeFields);
  }

  // 🔐 手机号脱敏
  result = maskPhoneNumbers(result);

  return result;
}

/**
 * 🔐 手机号脱敏
 */
function maskPhoneNumbers(obj) {
  if (!obj || typeof obj !== 'object') return obj;

  const result = Array.isArray(obj) ? [...obj] : { ...obj };

  for (const key of Object.keys(result)) {
    const value = result[key];

    if (key.toLowerCase().includes('phone') && typeof value === 'string') {
      // 手机号脱敏: 138****5678
      result[key] = value.replace(/(\d{3})\d{4}(\d{4})/, '$1****$2');
    } else if (key.toLowerCase().includes('idcard') && typeof value === 'string') {
      // 身份证脱敏: 530***********1234
      result[key] = value.replace(/(\d{3})\d{11}(\d{4})/, '$1***********$2');
    } else if (key.toLowerCase().includes('bankcard') && typeof value === 'string') {
      // 银行卡脱敏: ****1234
      result[key] = '****' + value.slice(-4);
    } else if (typeof value === 'object' && value !== null) {
      result[key] = maskPhoneNumbers(value);
    }
  }

  return result;
}

/**
 * 🔐 安全响应中间件
 * 🔐 Issue 1 Fix: 全局应用XSS过滤和敏感字段过滤
 */
function securityMiddleware(req, res, next) {
  // 保存原始json方法
  const originalJson = res.json.bind(res);

  // 🔐 重写json方法，自动过滤敏感字段并转义XSS
  res.json = function (data) {
    if (!data) return originalJson(data);

    // 1. 先过滤敏感字段
    let safeData = filterSensitiveFields(data);

    // 2. 对所有字符串字段进行XSS转义（防止存储型XSS）
    safeData = escapeAllStrings(safeData);

    // 3. 脱敏处理
    safeData = maskPhoneNumbers(safeData);

    return originalJson(safeData);
  };

  // 🔐 添加安全响应头
  res.set({
    'X-Content-Type-Options': 'nosniff',
    'X-Frame-Options': 'SAMEORIGIN',
    'X-XSS-Protection': '1; mode=block',
    'Cache-Control': 'no-store, no-cache, must-revalidate',
    'Pragma': 'no-cache'
  });

  next();
}

/**
 * 🔐 对对象中所有字符串进行XSS转义
 */
function escapeAllStrings(obj, depth = 0) {
  // 防止递归过深
  if (depth > 10) return obj;

  if (!obj || typeof obj !== 'object') return obj;

  const result = Array.isArray(obj) ? [...obj] : { ...obj };

  for (const key of Object.keys(result)) {
    const value = result[key];

    if (typeof value === 'string') {
      // 跳过已脱敏的字段
      if (key.toLowerCase().includes('phone') ||
          key.toLowerCase().includes('masked') ||
          value.includes('****')) {
        continue;
      }
      result[key] = escapeHtml(value);
    } else if (typeof value === 'object' && value !== null) {
      result[key] = escapeAllStrings(value, depth + 1);
    }
  }

  return result;
}

/**
 * 🔐 验证输入参数
 */
function validateInput(data, rules) {
  const errors = [];

  for (const [field, rule] of Object.entries(rules)) {
    const value = data[field];

    // 必填检查
    if (rule.required && (value === undefined || value === null || value === '')) {
      errors.push(`${field}不能为空`);
      continue;
    }

    if (value === undefined || value === null) continue;

    // 类型检查
    if (rule.type === 'string' && typeof value !== 'string') {
      errors.push(`${field}必须是字符串`);
    } else if (rule.type === 'number' && typeof value !== 'number') {
      errors.push(`${field}必须是数字`);
    } else if (rule.type === 'array' && !Array.isArray(value)) {
      errors.push(`${field}必须是数组`);
    }

    // 长度检查
    if (rule.maxLength && typeof value === 'string' && value.length > rule.maxLength) {
      errors.push(`${field}长度不能超过${rule.maxLength}`);
    }

    // 正则检查
    if (rule.pattern && typeof value === 'string' && !rule.pattern.test(value)) {
      errors.push(rule.message || `${field}格式不正确`);
    }

    // 手机号格式
    if (rule.phone && typeof value === 'string' && !/^1[3-9]\d{9}$/.test(value)) {
      errors.push(`${field}必须是有效的手机号`);
    }
  }

  return errors;
}

module.exports = {
  escapeHtml,
  escapeObject,
  escapeAllStrings,
  filterSensitiveFields,
  safeResponse,
  maskPhoneNumbers,
  securityMiddleware,
  validateInput
};
