/**
 * 认证模块集成测试
 * 测试登录、Token验证等认证相关功能
 */
const request = require('supertest');
const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

// Mock database query
const mockQuery = jest.fn();

// Mock auth router
const authRouter = express.Router();

// Token生成函数
function generateToken(user) {
  return jwt.sign(
    { id: user.id, username: user.username, role: user.role },
    process.env.JWT_SECRET || 'test-secret',
    { expiresIn: '24h' }
  );
}

// Token验证函数
function verifyToken(token) {
  try {
    return jwt.verify(token, process.env.JWT_SECRET || 'test-secret');
  } catch {
    return null;
  }
}

// 认证中间件
function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization;
  
  if (!authHeader) {
    return res.status(401).json({ code: 401, message: '未登录，请先登录' });
  }
  
  let token = authHeader;
  if (authHeader.startsWith('Bearer ')) {
    token = authHeader.substring(7);
  }
  
  const decoded = verifyToken(token);
  if (!decoded) {
    return res.status(401).json({ code: 401, message: '登录已过期，请重新登录' });
  }
  
  req.user = { id: decoded.id, username: decoded.username, role: decoded.role };
  next();
}

// 登录路由
authRouter.post('/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    
    if (!username || !password) {
      return res.status(400).json({ code: 400, message: '用户名和密码不能为空' });
    }
    
    // Mock: 查找用户
    if (username === 'admin' && password === 'admin123') {
      const token = generateToken({ id: 1, username: 'admin', role: 'admin' });
      return res.json({
        code: 0,
        message: '登录成功',
        data: {
          token,
          user: { id: 1, username: 'admin', realname: '管理员' }
        }
      });
    }
    
    if (username === 'lotus' && password === 'test123') {
      const token = generateToken({ id: 100, username: 'lotus', role: 'user' });
      return res.json({
        code: 0,
        message: '登录成功',
        data: {
          token,
          user: { id: 100, username: 'lotus', realname: 'Lotus用户' }
        }
      });
    }
    
    return res.status(401).json({ code: 401, message: '用户名或密码错误' });
  } catch (error) {
    return res.status(500).json({ code: 500, message: '系统异常' });
  }
});

// 获取当前用户信息
authRouter.get('/profile', authMiddleware, (req, res) => {
  res.json({
    code: 0,
    data: {
      id: req.user.id,
      username: req.user.username,
      role: req.user.role
    }
  });
});

// 验证Token
authRouter.get('/verify', (req, res) => {
  const authHeader = req.headers.authorization;
  
  if (!authHeader) {
    return res.status(401).json({ code: 401, message: '未登录' });
  }
  
  let token = authHeader;
  if (authHeader.startsWith('Bearer ')) {
    token = authHeader.substring(7);
  }
  
  const decoded = verifyToken(token);
  if (!decoded) {
    return res.status(401).json({ code: 401, message: 'Token无效' });
  }
  
  res.json({ code: 0, message: 'Token有效', data: { valid: true } });
});

// Setup test app
const app = express();
app.use(express.json());
app.use('/api/auth', authRouter);

describe('认证模块集成测试', () => {
  
  describe('POST /api/auth/login', () => {
    test('正确账号密码登录成功', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: 'admin123' });
      
      expect(response.status).toBe(200);
      expect(response.body.code).toBe(0);
      expect(response.body.data.token).toBeDefined();
      expect(response.body.data.user.username).toBe('admin');
    });
    
    test('Lotus测试账号登录', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'lotus', password: 'test123' });
      
      expect(response.status).toBe(200);
      expect(response.body.code).toBe(0);
      expect(response.body.data.user.username).toBe('lotus');
    });
    
    test('错误密码登录失败', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: 'wrongpassword' });
      
      expect(response.status).toBe(401);
      expect(response.body.code).toBe(401);
      expect(response.body.message).toContain('错误');
    });
    
    test('不存在的用户登录失败', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'nonexistent', password: 'password' });
      
      expect(response.status).toBe(401);
      expect(response.body.code).toBe(401);
    });
    
    test('空用户名登录失败', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: '', password: 'admin123' });
      
      expect(response.status).toBe(400);
      expect(response.body.code).toBe(400);
    });
    
    test('空密码登录失败', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: '' });
      
      expect(response.status).toBe(400);
    });
    
    test('缺少参数登录失败', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({});
      
      expect(response.status).toBe(400);
      expect(response.body.message).toContain('不能为空');
    });
    
    test('登录响应包含Token', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: 'admin123' });
      
      const token = response.body.data.token;
      expect(token.split('.').length).toBe(3); // JWT格式验证
    });
  });
  
  describe('GET /api/auth/profile', () => {
    test('带Token获取用户信息成功', async () => {
      // 先登录获取token
      const loginRes = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: 'admin123' });
      
      const token = loginRes.body.data.token;
      
      // 使用token获取profile
      const response = await request(app)
        .get('/api/auth/profile')
        .set('Authorization', `Bearer ${token}`);
      
      expect(response.status).toBe(200);
      expect(response.body.code).toBe(0);
      expect(response.body.data.username).toBe('admin');
    });
    
    test('无Token获取用户信息失败', async () => {
      const response = await request(app)
        .get('/api/auth/profile');
      
      expect(response.status).toBe(401);
      expect(response.body.code).toBe(401);
    });
    
    test('无效Token获取用户信息失败', async () => {
      const response = await request(app)
        .get('/api/auth/profile')
        .set('Authorization', 'Bearer invalid.token.here');
      
      expect(response.status).toBe(401);
    });
    
    test('过期Token获取用户信息失败', async () => {
      const expiredToken = jwt.sign(
        { id: 1, username: 'admin', role: 'admin' },
        process.env.JWT_SECRET || 'test-secret',
        { expiresIn: '-1s' }
      );
      
      const response = await request(app)
        .get('/api/auth/profile')
        .set('Authorization', `Bearer ${expiredToken}`);
      
      expect(response.status).toBe(401);
    });
    
    test('普通用户获取自己的信息', async () => {
      const loginRes = await request(app)
        .post('/api/auth/login')
        .send({ username: 'lotus', password: 'test123' });
      
      const token = loginRes.body.data.token;
      
      const response = await request(app)
        .get('/api/auth/profile')
        .set('Authorization', `Bearer ${token}`);
      
      expect(response.status).toBe(200);
      expect(response.body.data.username).toBe('lotus');
      expect(response.body.data.role).toBe('user');
    });
  });
  
  describe('GET /api/auth/verify', () => {
    test('有效Token验证通过', async () => {
      const loginRes = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: 'admin123' });
      
      const token = loginRes.body.data.token;
      
      const response = await request(app)
        .get('/api/auth/verify')
        .set('Authorization', `Bearer ${token}`);
      
      expect(response.status).toBe(200);
      expect(response.body.code).toBe(0);
      expect(response.body.data.valid).toBe(true);
    });
    
    test('无Token验证失败', async () => {
      const response = await request(app)
        .get('/api/auth/verify');
      
      expect(response.status).toBe(401);
    });
    
    test('无效Token验证失败', async () => {
      const response = await request(app)
        .get('/api/auth/verify')
        .set('Authorization', 'Bearer faketoken');
      
      expect(response.status).toBe(401);
    });
  });
  
  describe('JWT Token格式验证', () => {
    test('生成的Token格式正确', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: 'admin123' });
      
      const token = response.body.data.token;
      const parts = token.split('.');
      
      expect(parts.length).toBe(3);
      expect(parts[0]).toMatch(/^[A-Za-z0-9_-]+$/); // Header
      expect(parts[1]).toMatch(/^[A-Za-z0-9_-]+$/); // Payload
      expect(parts[2]).toMatch(/^[A-Za-z0-9_-]+$/); // Signature
    });
    
    test('Token payload包含正确信息', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ username: 'admin', password: 'admin123' });
      
      const token = response.body.data.token;
      const decoded = jwt.decode(token);
      
      expect(decoded.id).toBe(1);
      expect(decoded.username).toBe('admin');
      expect(decoded.role).toBe('admin');
      expect(decoded.exp).toBeDefined();
      expect(decoded.iat).toBeDefined();
    });
  });
});
