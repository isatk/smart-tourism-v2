'use strict';
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { JWT_SECRET } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();

// 商家类型枚举
const BUSINESS_TYPES = {
  PLATFORM_ADMIN: 'platform_admin',
  SCENIC_SPOT: 'scenic_spot',
  HOTEL: 'hotel',
  RESTAURANT: 'restaurant'
};

// 中间件：验证商家登录token
function businessAuth(req, res, next) {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) {
    return res.status(401).json({ code: 401, message: '未登录' });
  }
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    if (decoded.businessType !== 'business') {
      return res.status(403).json({ code: 403, message: '非商家账号' });
    }
    req.businessUser = decoded;
    next();
  } catch (error) {
    return res.status(401).json({ code: 401, message: '登录已过期' });
  }
}

// POST /api/business/login - 商家登录
router.post('/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    if (!username || !password) {
      return res.status(400).json({ code: 400, message: '用户名和密码不能为空' });
    }

    const users = await query('SELECT * FROM business_users WHERE username = ? AND status = 1', [username]);
    if (users.length === 0) {
      return res.status(401).json({ code: 401, message: '用户名或密码错误' });
    }

    const user = users[0];
    const isValid = await bcrypt.compare(password, user.password);
    if (!isValid) {
      return res.status(401).json({ code: 401, message: '用户名或密码错误' });
    }

    const token = jwt.sign(
      { id: user.id, username: user.username, businessType: 'business', type: user.type, businessId: user.business_id },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    await query('UPDATE business_users SET last_login_time = NOW() WHERE id = ?', [user.id]);

    res.json({
      code: 0,
      message: '登录成功',
      data: {
        token,
        user: {
          id: user.id,
          username: user.username,
          realname: user.realname,
          phone: user.phone,
          type: user.type,
          businessId: user.business_id,
          businessName: user.business_name
        }
      }
    });
  } catch (error) {
    console.error('商家登录错误:', error);
    res.status(500).json({ code: 500, message: '登录失败' });
  }
});

// ==================== 商户注册 ====================

/**
 * POST /api/business/register
 * 商户注册接口
 * 🔐 Issue 2 Fix: 添加完整的商户注册流程
 */
router.post('/register', async (req, res) => {
  try {
    const {
      username, password, confirmPassword,
      businessName, businessType,
      contactName, contactPhone, contactEmail,
      province, city, district, address,
      licenseNo, licenseImg,
      bankName, bankBranch, bankAccount, bankUsername
    } = req.body;

    // 1. 参数校验
    const errors = [];

    if (!username || username.length < 4) {
      errors.push('用户名至少4个字符');
    }
    if (!/^[a-zA-Z0-9_]+$/.test(username)) {
      errors.push('用户名只能包含字母、数字和下划线');
    }
    if (!password || password.length < 8) {
      errors.push('密码至少8个字符');
    }
    if (!/[A-Za-z]/.test(password) || !/\d/.test(password)) {
      errors.push('密码必须包含字母和数字');
    }
    if (password !== confirmPassword) {
      errors.push('两次密码输入不一致');
    }
    if (!businessName || businessName.length < 2) {
      errors.push('商户名称至少2个字符');
    }
    if (!businessType || !Object.values(BUSINESS_TYPES).includes(businessType)) {
      errors.push('无效的商户类型');
    }
    if (!contactName) {
      errors.push('联系人姓名不能为空');
    }
    if (!contactPhone || !/^1[3-9]\d{9}$/.test(contactPhone)) {
      errors.push('请输入有效的手机号');
    }
    if (contactEmail && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(contactEmail)) {
      errors.push('邮箱格式不正确');
    }

    if (errors.length > 0) {
      return res.status(400).json({ code: 400, message: errors.join('；') });
    }

    // 2. 检查用户名唯一性
    const [existingUsers] = await query(
      'SELECT id FROM business_users WHERE username = ?',
      [username]
    );
    if (existingUsers.length > 0) {
      return res.status(400).json({ code: 400, message: '用户名已存在' });
    }

    // 3. 检查商户名称唯一性
    const [existingBusinesses] = await query(
      'SELECT id FROM merchants WHERE name = ?',
      [businessName]
    );
    if (existingBusinesses.length > 0) {
      return res.status(400).json({ code: 400, message: '商户名称已存在' });
    }

    // 4. 创建商户记录（待审核状态）
    const merchantResult = await query(
      `INSERT INTO merchants (name, type, contact_name, contact_phone, contact_email,
        province, city, district, address, license_no, license_img,
        bank_name, bank_branch, bank_account, bank_username,
        status, create_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', NOW())`,
      [businessName, businessType, contactName, contactPhone, contactEmail || '',
       province || '', city || '', district || '', address || '',
       licenseNo || '', licenseImg || '',
       bankName || '', bankBranch || '', bankAccount || '', bankUsername || '']
    );

    const merchantId = merchantResult.insertId;

    // 5. 创建商户管理员账号
    const hashedPassword = await bcrypt.hash(password, 12);
    const [userResult] = await query(
      `INSERT INTO business_users (username, password, realname, phone, type, business_id, business_name, status, create_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())`,
      [username, hashedPassword, contactName, contactPhone, businessType, merchantId, businessName, 1]
    );

    // 6. 记录注册日志
    await query(
      `INSERT INTO merchant_logs (merchant_id, operator_id, operator_name, action, content, create_time)
       VALUES (?, ?, ?, 'register', '商户注册申请', NOW())`,
      [merchantId, userResult.insertId, contactName]
    );

    console.log(`✅ 商户注册申请: ${businessName}, 类型: ${businessType}, 联系人: ${contactName}`);

    // 7. 返回结果（需要等待平台审核）
    res.json({
      code: 0,
      message: '注册申请已提交，请等待平台审核',
      data: {
        merchantId,
        username,
        businessName,
        businessType,
        status: 'pending',
       审核说明: '审核通常需要1-3个工作日，请保持手机畅通'
      }
    });

  } catch (error) {
    console.error('商户注册错误:', error);
    res.status(500).json({ code: 500, message: '注册失败，请稍后重试' });
  }
});

// ==================== 商户状态查询 ====================

/**
 * GET /api/business/register/status
 * 查询商户注册审核状态
 * 🔐 Issue 2 Fix: 添加审核状态查询
 */
router.get('/register/status', async (req, res) => {
  try {
    const { merchantId, username } = req.query;

    if (!merchantId && !username) {
      return res.status(400).json({ code: 400, message: '请提供商户ID或用户名' });
    }

    let merchant;
    if (merchantId) {
      const [rows] = await query(
        'SELECT id, name, type, status, reject_reason, create_time FROM merchants WHERE id = ?',
        [merchantId]
      );
      merchant = rows[0];
    } else {
      const [users] = await query(
        'SELECT business_id FROM business_users WHERE username = ?',
        [username]
      );
      if (users.length > 0) {
        const [rows] = await query(
          'SELECT id, name, type, status, reject_reason, create_time FROM merchants WHERE id = ?',
          [users[0].business_id]
        );
        merchant = rows[0];
      }
    }

    if (!merchant) {
      return res.status(404).json({ code: 404, message: '未找到商户信息' });
    }

    const statusMap = {
      'pending': '待审核',
      'active': '已通过',
      'disabled': '已禁用',
      'rejected': '已拒绝'
    };

    res.json({
      code: 0,
      data: {
        merchantId: merchant.id,
        businessName: merchant.name,
        businessType: merchant.type,
        status: merchant.status,
        statusText: statusMap[merchant.status] || merchant.status,
        rejectReason: merchant.reject_reason,
        createTime: merchant.create_time
      }
    });

  } catch (error) {
    console.error('查询审核状态错误:', error);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

// GET /api/business/profile - 获取商家信息
router.get('/profile', businessAuth, async (req, res) => {
  try {
    const user = req.businessUser;
    const rows = await query('SELECT id, username, realname, phone, type, business_id, business_name, status, last_login_time, create_time FROM business_users WHERE id = ?', [user.id]);
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '用户不存在' });
    }
    const u = rows[0];

    // 获取关联商家的统计信息
    let stats = { totalOrders: 0, todayOrders: 0, totalRevenue: 0 };
    try {
      if (u.type === BUSINESS_TYPES.SCENIC_SPOT && u.business_id) {
        const [orderRows] = await require('../db/database').getPool().execute(
          'SELECT COUNT(*) as c, SUM(actual_price) as s FROM orders WHERE type = "ticket" AND item_id = ?',
          [u.business_id]
        );
        stats.totalOrders = orderRows[0].c || 0;
        stats.totalRevenue = parseFloat(orderRows[0].s || 0);
      } else if (u.type === BUSINESS_TYPES.HOTEL && u.business_id) {
        const [orderRows] = await require('../db/database').getPool().execute(
          'SELECT COUNT(*) as c, SUM(actual_price) as s FROM orders WHERE type = "hotel" AND item_id = ?',
          [u.business_id]
        );
        stats.totalOrders = orderRows[0].c || 0;
        stats.totalRevenue = parseFloat(orderRows[0].s || 0);
      } else if (u.type === BUSINESS_TYPES.RESTAURANT && u.business_id) {
        const [orderRows] = await require('../db/database').getPool().execute(
          'SELECT COUNT(*) as c, SUM(actual_price) as s FROM orders WHERE type = "restaurant" AND item_id = ?',
          [u.business_id]
        );
        stats.totalOrders = orderRows[0].c || 0;
        stats.totalRevenue = parseFloat(orderRows[0].s || 0);
      } else if (u.type === BUSINESS_TYPES.PLATFORM_ADMIN) {
        const [orderRows] = await require('../db/database').getPool().execute(
          'SELECT COUNT(*) as c, SUM(actual_price) as s FROM orders'
        );
        stats.totalOrders = orderRows[0].c || 0;
        stats.totalRevenue = parseFloat(orderRows[0].s || 0);
      }
    } catch (e) { /* stats remain 0 */ }

    res.json({
      code: 0,
      data: {
        id: u.id,
        username: u.username,
        realname: u.realname,
        phone: u.phone,
        type: u.type,
        typeName: getTypeName(u.type),
        businessId: u.business_id,
        businessName: u.business_name,
        lastLoginTime: u.last_login_time,
        createTime: u.create_time,
        stats
      }
    });
  } catch (error) {
    console.error('获取商家信息错误:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/business/:type/:id/orders - 获取商家订单
router.get('/:type/:id/orders', businessAuth, async (req, res) => {
  try {
    const { type, id } = req.params;
    const { page = 1, pageSize = 10, status = '', keyword = '' } = req.query;
    const user = req.businessUser;

    // 权限控制：商家只能查看自己商家的订单
    if (user.type !== BUSINESS_TYPES.PLATFORM_ADMIN) {
      if (String(id) !== String(user.businessId) || user.type !== type) {
        return res.status(403).json({ code: 403, message: '无权访问此商家数据' });
      }
    }

    let whereClause = 'item_id = ? AND type = ?';
    const params = [parseInt(id), type];

    if (status) {
      whereClause += ' AND status = ?';
      params.push(status);
    }
    if (keyword) {
      whereClause += ' AND (order_no LIKE ? OR item_name LIKE ? OR contact_name LIKE ?)';
      params.push(`%${keyword}%`, `%${keyword}%`, `%${keyword}%`);
    }

    const [countResult] = await require('../db/database').getPool().execute(
      `SELECT COUNT(*) as total FROM orders WHERE ${whereClause}`, params
    );
    const total = countResult[0].total;

    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const [list] = await require('../db/database').getPool().execute(
      `SELECT * FROM orders WHERE ${whereClause} ORDER BY create_time DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );

    res.json({ code: 0, data: { list, total } });
  } catch (error) {
    console.error('查询商家订单错误:', error);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

// PUT /api/business/:type/:id/orders/:orderId/confirm - 确认订单
router.put('/:type/:id/orders/:orderId/confirm', businessAuth, async (req, res) => {
  try {
    const { type, id, orderId } = req.params;
    const user = req.businessUser;

    // 权限控制
    if (user.type !== BUSINESS_TYPES.PLATFORM_ADMIN) {
      if (String(id) !== String(user.businessId) || user.type !== type) {
        return res.status(403).json({ code: 403, message: '无权操作此订单' });
      }
    }

    const orderTypeMap = { scenic_spot: 'ticket', hotel: 'hotel', restaurant: 'restaurant' };
    const expectedType = orderTypeMap[type];
    if (!expectedType) {
      return res.status(400).json({ code: 400, message: '无效的商家类型' });
    }

    // 更新订单状态
    await query("UPDATE orders SET status = 'paid', pay_time = NOW() WHERE id = ? AND type = ? AND item_id = ?", [orderId, expectedType, id]);

    const rows = await query('SELECT * FROM orders WHERE id = ?', [orderId]);
    res.json({ code: 0, message: '订单已确认', data: rows[0] || null });
  } catch (error) {
    console.error('确认订单错误:', error);
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

// GET /api/business/businesses - 获取可选商家列表（平台管理员用）
router.get('/businesses', businessAuth, async (req, res) => {
  try {
    const user = req.businessUser;
    if (user.type !== BUSINESS_TYPES.PLATFORM_ADMIN) {
      return res.status(403).json({ code: 403, message: '仅平台管理员可用' });
    }

    const { type } = req.query; // scenic_spot / hotel / restaurant
    let sql = '';
    const params = [];

    if (type === 'scenic_spot') {
      sql = 'SELECT id, name as business_name FROM attractions WHERE status = "active"';
    } else if (type === 'hotel') {
      sql = 'SELECT id, name as business_name FROM hotels WHERE status = "active"';
    } else if (type === 'restaurant') {
      sql = 'SELECT id, name as business_name FROM restaurants WHERE status = "active"';
    } else {
      // 返回所有类型
      const [a] = await require('../db/database').getPool().execute('SELECT id, name as business_name, "scenic_spot" as type FROM attractions WHERE status = "active"');
      const [h] = await require('../db/database').getPool().execute('SELECT id, name as business_name, "hotel" as type FROM hotels WHERE status = "active"');
      const [r] = await require('../db/database').getPool().execute('SELECT id, name as business_name, "restaurant" as type FROM restaurants WHERE status = "active"');
      return res.json({ code: 0, data: { scenicSpots: a, hotels: h, restaurants: r } });
    }

    const [rows] = await require('../db/database').getPool().execute(sql, params);
    res.json({ code: 0, data: rows });
  } catch (error) {
    console.error('获取商家列表错误:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/business/users - 商家用户列表（平台管理员用）
router.get('/users', businessAuth, async (req, res) => {
  try {
    const user = req.businessUser;
    if (user.type !== BUSINESS_TYPES.PLATFORM_ADMIN) {
      return res.status(403).json({ code: 403, message: '仅平台管理员可用' });
    }

    const { type = '', keyword = '', page = 1, pageSize = 20 } = req.query;
    let whereClause = '1=1';
    const params = [];

    if (type) {
      whereClause += ' AND type = ?';
      params.push(type);
    }
    if (keyword) {
      whereClause += ' AND (username LIKE ? OR realname LIKE ? OR business_name LIKE ?)';
      params.push(`%${keyword}%`, `%${keyword}%`, `%${keyword}%`);
    }

    const [countResult] = await require('../db/database').getPool().execute(
      `SELECT COUNT(*) as total FROM business_users WHERE ${whereClause}`, params
    );
    const total = countResult[0].total;

    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const [list] = await require('../db/database').getPool().execute(
      `SELECT id, username, realname, phone, type, business_id, business_name, status, last_login_time, create_time FROM business_users WHERE ${whereClause} ORDER BY id DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );

    res.json({ code: 0, data: { list, total } });
  } catch (error) {
    console.error('获取商家用户列表错误:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/business/users - 新增商家用户
router.post('/users', businessAuth, async (req, res) => {
  try {
    const user = req.businessUser;
    if (user.type !== BUSINESS_TYPES.PLATFORM_ADMIN) {
      return res.status(403).json({ code: 403, message: '仅平台管理员可用' });
    }

    const { username, password, realname, phone, type, businessId, businessName } = req.body;
    if (!username || !password || !type) {
      return res.status(400).json({ code: 400, message: '用户名、密码、类型不能为空' });
    }

    // 检查用户名唯一性
    const [existing] = await require('../db/database').getPool().execute(
      'SELECT id FROM business_users WHERE username = ?', [username]
    );
    if (existing.length > 0) {
      return res.status(400).json({ code: 400, message: '用户名已存在' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const [result] = await require('../db/database').getPool().execute(
      'INSERT INTO business_users (username, password, realname, phone, type, business_id, business_name, status, create_time, update_time) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())',
      [username, hashedPassword, realname || '', phone || '', type, businessId || null, businessName || '', 1]
    );

    res.json({ code: 0, message: '添加成功', data: { id: result.insertId } });
  } catch (error) {
    console.error('添加商家用户错误:', error);
    res.status(500).json({ code: 500, message: '添加失败' });
  }
});

// PUT /api/business/users/:id - 编辑商家用户
router.put('/users/:id', businessAuth, async (req, res) => {
  try {
    const user = req.businessUser;
    if (user.type !== BUSINESS_TYPES.PLATFORM_ADMIN) {
      return res.status(403).json({ code: 403, message: '仅平台管理员可用' });
    }

    const { id } = req.params;
    const { realname, phone, type, businessId, businessName, status, password } = req.body;

    let sql = 'UPDATE business_users SET realname = ?, phone = ?, type = ?, business_id = ?, business_name = ?, status = ?, update_time = NOW()';
    const params = [realname || '', phone || '', type, businessId || null, businessName || '', status !== undefined ? status : 1];

    if (password) {
      const hashedPassword = await bcrypt.hash(password, 10);
      sql += ', password = ?';
      params.push(hashedPassword);
    }
    sql += ' WHERE id = ?';
    params.push(id);

    await require('../db/database').getPool().execute(sql, params);
    res.json({ code: 0, message: '更新成功' });
  } catch (error) {
    console.error('更新商家用户错误:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/business/users/:id - 删除商家用户
router.delete('/users/:id', businessAuth, async (req, res) => {
  try {
    const user = req.businessUser;
    if (user.type !== BUSINESS_TYPES.PLATFORM_ADMIN) {
      return res.status(403).json({ code: 403, message: '仅平台管理员可用' });
    }
    await query('DELETE FROM business_users WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除商家用户错误:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

// 获取商家类型名称
function getTypeName(type) {
  const map = {
    'platform_admin': '平台管理员',
    'scenic_spot': '景区管理员',
    'hotel': '酒店管理员',
    'restaurant': '餐厅管理员'
  };
  return map[type] || type;
}

module.exports = router;
