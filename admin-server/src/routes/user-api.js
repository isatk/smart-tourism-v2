const express = require('express');
const bcrypt = require('bcryptjs');
const { authMiddleware, generateToken, mockUsers } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();

// ==================== 安全配置 ====================

// JWT密钥必须从环境变量读取
const JWT_SECRET = process.env.JWT_SECRET;
if (process.env.NODE_ENV === 'production' && !JWT_SECRET) {
  console.error('❌ FATAL: JWT_SECRET environment variable is required');
  process.exit(1);
}

// 🔐 登录限流配置（内存存储，生产环境应使用Redis）
const loginAttempts = new Map();
const MAX_ATTEMPTS = 5;
const LOCKOUT_TIME = 15 * 60 * 1000; // 15分钟

function checkLoginAttempts(identifier) {
  const record = loginAttempts.get(identifier);
  if (!record) return { allowed: true, remaining: MAX_ATTEMPTS };

  const now = Date.now();
  if (now > record.lockUntil) {
    loginAttempts.delete(identifier);
    return { allowed: true, remaining: MAX_ATTEMPTS };
  }

  const remaining = Math.ceil((record.lockUntil - now) / 1000);
  return {
    allowed: false,
    remaining: 0,
    lockRemaining: remaining,
    lockUntil: new Date(record.lockUntil).toISOString()
  };
}

function recordFailedAttempt(identifier) {
  const record = loginAttempts.get(identifier) || { count: 0, lockUntil: 0 };
  record.count++;

  if (record.count >= MAX_ATTEMPTS) {
    record.lockUntil = Date.now() + LOCKOUT_TIME;
    console.warn(`🔒 账户已锁定: ${identifier}, 锁定至: ${new Date(record.lockUntil).toISOString()}`);
  }

  loginAttempts.set(identifier, record);
  return record;
}

function clearLoginAttempts(identifier) {
  loginAttempts.delete(identifier);
}

// ==================== 用户登录 ====================

/**
 * POST /user/login
 * 用户登录接口
 * 🔐 已添加登录限流保护
 */
router.post('/login', async (req, res) => {
  const { phone, password, type = 'phone' } = req.body;

  // 1. 参数校验
  if (!phone || !password) {
    return res.status(400).json({
      code: 400,
      message: '请输入手机号和密码'
    });
  }

  // 🔐 手机号格式校验
  const phoneRegex = /^1[3-9]\d{9}$/;
  if (!phoneRegex.test(phone)) {
    return res.status(400).json({
      code: 400,
      message: '手机号格式不正确'
    });
  }

  // 2. 🔐 检查登录限制
  const attemptCheck = checkLoginAttempts(phone);
  if (!attemptCheck.allowed) {
    return res.status(429).json({
      code: 429,
      message: `登录尝试次数过多，请${Math.ceil(attemptCheck.lockRemaining / 60)}分钟后再试`
    });
  }

  try {
    let user;
    let userType = 'miniapp'; // 默认小程序用户

    if (type === 'admin') {
      // 🔐 管理员登录使用模拟用户（生产环境应查数据库）
      user = mockUsers.find(u => u.username === phone);
      userType = 'admin';
    } else {
      // 小程序用户登录
      const users = await query(
        'SELECT * FROM users WHERE phone = ? AND status = 1 LIMIT 1',
        [phone]
      );
      user = users[0];
    }

    // 🔐 用户不存在时返回模糊错误信息，防止用户枚举
    if (!user) {
      recordFailedAttempt(phone);
      return res.status(401).json({
        code: 401,
        message: '手机号或密码错误'
      });
    }

    // 3. 🔐 验证密码
    let isValidPassword = false;

    if (type === 'admin') {
      isValidPassword = await bcrypt.compare(password, user.password);
    } else {
      isValidPassword = await bcrypt.compare(password, user.password || user.pwd);
    }

    if (!isValidPassword) {
      const attempt = recordFailedAttempt(phone);
      const remaining = MAX_ATTEMPTS - attempt.count;
      clearLoginAttempts(phone); // 清除记录，保持一致性

      return res.status(401).json({
        code: 401,
        message: remaining > 0 ? `手机号或密码错误，剩余${remaining}次尝试机会` : '手机号或密码错误'
      });
    }

    // 4. 🔐 登录成功，清除失败记录
    clearLoginAttempts(phone);

    // 5. 生成Token
    const tokenPayload = {
      id: user.id,
      username: user.username || user.nickname || phone,
      phone: user.phone,
      role: type === 'admin' ? 'admin' : 'user'
    };

    const token = generateToken(tokenPayload);

    // 6. 🔐 更新最后登录时间和IP
    const ip = req.ip || req.connection?.remoteAddress;
    if (type !== 'admin') {
      await query(
        'UPDATE users SET last_login_time = NOW(), last_login_ip = ? WHERE id = ?',
        [ip, user.id]
      );
    }

    // 7. 返回结果
    res.json({
      code: 0,
      message: '登录成功',
      data: {
        token,
        userInfo: {
          id: user.id,
          username: user.username || user.nickname || phone,
          phone: maskPhone(user.phone),
          role: type === 'admin' ? 'admin' : 'user'
        },
        expiresIn: 8 * 60 * 60 // 8小时
      }
    });

    console.log(`✅ 用户登录成功: ${phone}, 类型: ${type}, IP: ${ip}`);

  } catch (error) {
    console.error('登录失败:', error);
    recordFailedAttempt(phone);
    res.status(500).json({
      code: 500,
      message: '登录失败，请稍后重试'
    });
  }
});

// ==================== 用户注册 ====================

/**
 * POST /user/register
 * 用户注册接口
 */
router.post('/register', async (req, res) => {
  const { phone, password, nickname, code } = req.body;

  // 1. 参数校验
  if (!phone || !password) {
    return res.status(400).json({
      code: 400,
      message: '请填写完整信息'
    });
  }

  // 2. 🔐 密码强度校验
  if (password.length < 8) {
    return res.status(400).json({
      code: 400,
      message: '密码长度至少8位'
    });
  }

  if (!/[A-Za-z]/.test(password) || !/\d/.test(password)) {
    return res.status(400).json({
      code: 400,
      message: '密码必须包含字母和数字'
    });
  }

  // 3. 🔐 验证码校验（生产环境应查Redis/数据库验证）
  if (process.env.NODE_ENV === 'production') {
    if (!code) {
      return res.status(400).json({
        code: 400,
        message: '请输入验证码'
      });
    }

    // TODO: 验证短信验证码
    // const validCode = await verifySMSCode(phone, code);
    // if (!validCode) {
    //   return res.status(400).json({ code: 400, message: '验证码错误或已过期' });
    // }
  }

  try {
    // 4. 检查手机号是否已注册
    const existing = await query(
      'SELECT id FROM users WHERE phone = ? LIMIT 1',
      [phone]
    );

    if (existing.length > 0) {
      return res.status(400).json({
        code: 400,
        message: '该手机号已注册，请直接登录'
      });
    }

    // 5. 🔐 密码加密（使用更强的盐）
    const salt = await bcrypt.genSalt(12);
    const hashedPassword = await bcrypt.hash(password, salt);

    // 6. 创建用户
    const [result] = await query(
      `INSERT INTO users (phone, password, nickname, status, create_time)
       VALUES (?, ?, ?, 1, NOW())`,
      [phone, hashedPassword, nickname || '用户' + phone.substring(7)]
    );

    // 7. 自动登录并返回Token
    const tokenPayload = {
      id: result.insertId,
      username: nickname || '用户' + phone.substring(7),
      phone,
      role: 'user'
    };

    const token = generateToken(tokenPayload);

    res.json({
      code: 0,
      message: '注册成功',
      data: {
        token,
        userInfo: {
          id: result.insertId,
          username: nickname || '用户' + phone.substring(7),
          phone: maskPhone(phone),
          role: 'user'
        }
      }
    });

    console.log(`✅ 新用户注册: ${phone}, 用户ID: ${result.insertId}`);

  } catch (error) {
    console.error('注册失败:', error);
    res.status(500).json({
      code: 500,
      message: '注册失败，请稍后重试'
    });
  }
});

// ==================== 获取用户信息 ====================

/**
 * GET /user/info
 * 获取当前登录用户信息
 */
router.get('/info', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;

    const users = await query(
      'SELECT id, phone, nickname, avatar, gender, level, balance, credit, create_time FROM users WHERE id = ? AND status = 1',
      [userId]
    );

    if (users.length === 0) {
      return res.status(404).json({
        code: 404,
        message: '用户不存在'
      });
    }

    const user = users[0];

    res.json({
      code: 0,
      data: {
        id: user.id,
        phone: maskPhone(user.phone),
        nickname: user.nickname,
        avatar: user.avatar,
        gender: user.gender,
        level: user.level,
        balance: user.balance,
        credit: user.credit,
        createTime: user.create_time
      }
    });
  } catch (error) {
    console.error('获取用户信息失败:', error);
    res.status(500).json({
      code: 500,
      message: '获取用户信息失败'
    });
  }
});

// ==================== 更新用户信息 ====================

/**
 * PUT /user/update
 * 更新用户信息
 */
router.put('/update', authMiddleware, async (req, res) => {
  const userId = req.user.id;
  const { nickname, avatar, gender } = req.body;

  try {
    const updates = [];
    const params = [];

    if (nickname !== undefined) {
      updates.push('nickname = ?');
      params.push(nickname);
    }
    if (avatar !== undefined) {
      updates.push('avatar = ?');
      params.push(avatar);
    }
    if (gender !== undefined) {
      updates.push('gender = ?');
      params.push(gender);
    }

    if (updates.length === 0) {
      return res.status(400).json({
        code: 400,
        message: '没有需要更新的字段'
      });
    }

    params.push(userId);
    await query(
      `UPDATE users SET ${updates.join(', ')}, update_time = NOW() WHERE id = ?`,
      params
    );

    res.json({
      code: 0,
      message: '更新成功'
    });
  } catch (error) {
    console.error('更新用户信息失败:', error);
    res.status(500).json({
      code: 500,
      message: '更新失败'
    });
  }
});

// ==================== 辅助函数 ====================

function maskPhone(phone) {
  if (!phone || phone.length < 11) return phone;
  return phone.substring(0, 3) + '****' + phone.substring(7);
}

module.exports = router;
