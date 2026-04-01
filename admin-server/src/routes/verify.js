const express = require('express');
const { authMiddleware, requireRole, logSensitiveOperation } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();

// ==================== 核销码验证 ====================

/**
 * POST /verify/code
 * 验证核销码（管理员/商户可用）
 * 🔐 需要管理员或商户权限
 */
router.post('/code', authMiddleware, requireRole(['admin', 'merchant']), async (req, res) => {
  const { verifyCode } = req.body;
  const operatorId = req.user.id;
  const operatorName = req.user.username;

  // 🔐 参数校验
  if (!verifyCode || typeof verifyCode !== 'string') {
    return res.status(400).json({
      code: 400,
      message: '请输入有效的核销码'
    });
  }

  // 🔐 脱敏日志（不记录完整核销码）
  logSensitiveOperation(req, `verify_code:${verifyCode.substring(0, 3)}***`);

  try {
    // 查询订单
    const orders = await query(
      'SELECT * FROM orders WHERE verify_code = ?',
      [verifyCode]
    );

    if (orders.length === 0) {
      // 🔐 记录验证失败日志
      await query(
        `INSERT INTO verify_logs (verify_code, operator_id, operator_name, result, remark, create_time)
         VALUES (?, ?, ?, 'fail', '核销码不存在', NOW())`,
        [verifyCode, operatorId, operatorName]
      );

      return res.json({
        code: 404,
        message: '核销码不存在'
      });
    }

    const order = orders[0];

    // 🔐 记录验证日志
    await query(
      `INSERT INTO verify_logs (order_id, verify_code, operator_id, operator_name, result, remark, create_time)
       VALUES (?, ?, ?, ?, 'success', '核销码有效', NOW())`,
      [order.id, verifyCode, operatorId, operatorName]
    );

    // 🔐 返回订单关键信息（脱敏处理）
    res.json({
      code: 0,
      message: '核销码有效',
      data: {
        orderId: order.id,
        orderNo: order.order_no,
        itemName: order.item_name,
        itemImage: order.item_image,
        type: order.type,
        status: order.status,
        visitDate: order.visit_date,
        contactName: maskName(order.contact_name),
        contactPhone: maskPhone(order.contact_phone),
        quantity: order.quantity,
        actualPrice: order.actual_price
      }
    });

  } catch (e) {
    console.error('验证失败:', e);
    res.status(500).json({
      code: 500,
      message: '验证失败，请稍后重试'
    });
  }
});

// ==================== 执行核销 ====================

/**
 * POST /verify/execute
 * 执行核销操作（管理员/商户可用）
 * 🔐 需要管理员或商户权限
 * 🔐 订单必须属于当前商户（商户角色时）
 */
router.post('/execute', authMiddleware, requireRole(['admin', 'merchant']), async (req, res) => {
  const { verifyCode } = req.body;
  const operatorId = req.user.id;
  const operatorName = req.user.username;
  const userRole = req.user.role;

  if (!verifyCode) {
    return res.status(400).json({
      code: 400,
      message: '请输入核销码'
    });
  }

  logSensitiveOperation(req, `execute_verify:${verifyCode.substring(0, 3)}***`);

  try {
    // 查询订单
    const orders = await query(
      'SELECT * FROM orders WHERE verify_code = ?',
      [verifyCode]
    );

    if (orders.length === 0) {
      await query(
        `INSERT INTO verify_logs (verify_code, operator_id, operator_name, result, remark, create_time)
         VALUES (?, ?, ?, 'fail', '核销码不存在', NOW())`,
        [verifyCode, operatorId, operatorName]
      );

      return res.status(404).json({
        code: 404,
        message: '核销码不存在'
      });
    }

    const order = orders[0];

    // 🔐 商户权限验证：只能核销自己商户的订单
    if (userRole === 'merchant' && order.merchant_id !== req.user.merchantId) {
      await query(
        `INSERT INTO verify_logs (order_id, verify_code, operator_id, operator_name, result, remark, create_time)
         VALUES (?, ?, ?, ?, 'fail', '无权核销此订单', NOW())`,
        [order.id, verifyCode, operatorId, operatorName]
      );

      return res.status(403).json({
        code: 403,
        message: '无权核销此订单'
      });
    }

    // 🔐 验证订单状态
    if (order.status !== 'paid') {
      const statusMap = {
        'pending': '待支付',
        'used': '已核销',
        'refunding': '退款中',
        'refunded': '已退款',
        'cancelled': '已取消'
      };

      await query(
        `INSERT INTO verify_logs (order_id, verify_code, operator_id, operator_name, result, remark, create_time)
         VALUES (?, ?, ?, ?, 'fail', '订单状态不允许核销，当前状态: ${statusMap[order.status] || order.status}', NOW())`,
        [order.id, verifyCode, operatorId, operatorName]
      );

      return res.status(400).json({
        code: 400,
        message: `订单状态不允许核销（当前状态: ${statusMap[order.status] || order.status}）`
      });
    }

    // 🔐 执行核销（使用乐观锁防止并发）
    const result = await query(
      "UPDATE orders SET status = 'used', verify_time = NOW(), update_time = NOW() WHERE id = ? AND status = 'paid'",
      [order.id]
    );

    if (result.affectedRows === 0) {
      return res.status(409).json({
        code: 409,
        message: '核销失败，订单状态已更改，请刷新后重试'
      });
    }

    // 🔐 记录核销日志
    await query(
      `INSERT INTO verify_logs (order_id, verify_code, operator_id, operator_name, verify_way, result, remark, verify_time, create_time)
       VALUES (?, ?, ?, ?, 'manual', 'success', '核销成功', NOW(), NOW())`,
      [order.id, verifyCode, operatorId, operatorName]
    );

    console.log(`✅ 核销成功: orderId=${order.id}, orderNo=${order.order_no}, operator=${operatorName}`);

    res.json({
      code: 0,
      message: '核销成功',
      data: {
        orderId: order.id,
        orderNo: order.order_no,
        itemName: order.item_name,
        status: 'used',
        verifyTime: new Date().toISOString()
      }
    });

  } catch (e) {
    console.error('核销失败:', e);
    res.status(500).json({
      code: 500,
      message: '核销失败，请稍后重试'
    });
  }
});

// ==================== 核销日志查询 ====================

/**
 * GET /verify/logs
 * 查询核销日志（仅管理员）
 * 🔐 仅管理员可查看完整日志
 */
router.get('/logs', authMiddleware, requireRole(['admin']), async (req, res) => {
  const { page = 1, pageSize = 20, startDate, endDate, result } = req.query;

  try {
    let sql = `
      SELECT vl.*, o.order_no, o.item_name, o.type, u.username as operator_username
      FROM verify_logs vl
      LEFT JOIN orders o ON vl.order_id = o.id
      LEFT JOIN users u ON vl.operator_id = u.id
      WHERE 1=1
    `;
    const params = [];

    // 日期筛选
    if (startDate) {
      sql += ' AND DATE(vl.create_time) >= ?';
      params.push(startDate);
    }
    if (endDate) {
      sql += ' AND DATE(vl.create_time) <= ?';
      params.push(endDate);
    }

    // 结果筛选
    if (result) {
      sql += ' AND vl.result = ?';
      params.push(result);
    }

    // 查询总数
    const countSql = sql.replace('SELECT vl.*, o.order_no, o.item_name, o.type, u.username as operator_username', 'SELECT COUNT(*) as total');
    const [countResult] = await query(countSql, params);
    const total = countResult?.total || 0;

    // 分页查询
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    sql += ' ORDER BY vl.create_time DESC LIMIT ? OFFSET ?';
    params.push(parseInt(pageSize), offset);

    const logs = await query(sql, params);

    // 🔐 日志脱敏
    const sanitizedLogs = logs.map(log => ({
      id: log.id,
      orderNo: log.order_no,
      itemName: log.item_name,
      verifyCode: log.verify_code ? maskCode(log.verify_code) : null,
      operatorName: log.operator_name,
      result: log.result,
      remark: log.remark,
      verifyTime: log.verify_time,
      createTime: log.create_time
    }));

    res.json({
      code: 0,
      data: {
        list: sanitizedLogs,
        total,
        page: parseInt(page),
        pageSize: parseInt(pageSize)
      }
    });

  } catch (e) {
    console.error('查询日志失败:', e);
    res.status(500).json({
      code: 500,
      message: '查询失败'
    });
  }
});

// ==================== 辅助函数 ====================

/**
 * 手机号脱敏
 */
function maskPhone(phone) {
  if (!phone || phone.length < 11) return phone;
  return phone.substring(0, 3) + '****' + phone.substring(7);
}

/**
 * 姓名脱敏
 */
function maskName(name) {
  if (!name || name.length < 2) return name;
  return name.substring(0, 1) + '*';
}

/**
 * 核销码脱敏
 */
function maskCode(code) {
  if (!code || code.length < 6) return code;
  return code.substring(0, 3) + '***' + code.substring(code.length - 3);
}

module.exports = router;
