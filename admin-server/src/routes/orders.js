const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();
router.use(authMiddleware);

// 订单状态枚举
const ORDER_STATUS = {
  PENDING: 'pending',
  PAID: 'paid',
  CONFIRMING: 'confirming',
  USED: 'used',
  EXPIRED: 'expired',
  CANCELLED: 'cancelled',
  REFUNDING: 'refunding',
  REFUNDED: 'refunded',
  REJECTED: 'rejected'
};

// 状态流转规则（谁可以操作什么）
const TRANSITIONS = {
  [ORDER_STATUS.PENDING]: [ORDER_STATUS.PAID, ORDER_STATUS.CANCELLED],
  [ORDER_STATUS.PAID]: [ORDER_STATUS.REFUNDING],
  [ORDER_STATUS.REFUNDING]: [ORDER_STATUS.REFUNDED, ORDER_STATUS.REJECTED],
  [ORDER_STATUS.REJECTED]: [ORDER_STATUS.PAID]
};

// 验证状态是否可以转换
function canTransition(from, to) {
  return TRANSITIONS[from]?.includes(to) || false;
}

// ==================== 辅助函数 ====================

// 手机号脱敏
function maskPhone(phone) {
  if (!phone || phone.length < 11) return phone;
  return phone.substring(0, 3) + '****' + phone.substring(7);
}

/**
 * 🔐 Issue 4 Fix: 订单状态变更时通知各相关模块
 * 使用事件驱动模式，确保模块间数据同步
 */
async function notifyModules(orderId, event, data = {}) {
  const notifications = [];

  try {
    // 1. 通知分销模块（订单支付成功时计算佣金）
    if (event === 'orderPaid') {
      notifications.push(notifyDistribution(orderId, data));
    }

    // 2. 通知用户模块（更新消费记录）
    if (event === 'orderPaid' || event === 'orderCancelled') {
      notifications.push(notifyUserModule(orderId, event, data));
    }

    // 3. 记录模块通知日志
    if (notifications.length > 0) {
      await Promise.allSettled(notifications);
    }

    console.log(`📤 订单事件通知: orderId=${orderId}, event=${event}, notified=${notifications.length} modules`);

  } catch (error) {
    console.error('❌ 模块通知失败:', error);
    // 模块通知失败不影响主流程，只记录日志
  }
}

/**
 * 通知分销模块
 */
async function notifyDistribution(orderId, data) {
  try {
    const { order } = data;

    // 查询购买者的分销关系
    const [relation] = await query(
      'SELECT * FROM distribution_relations WHERE user_id = ? AND status = ?',
      [order.user_id, 'active']
    );

    if (!relation) {
      console.log('ℹ️ 无分销关系，跳过佣金计算');
      return { module: 'distribution', status: 'skipped', reason: 'no_relation' };
    }

    // 计算佣金（简化版，实际应调用分销模块）
    const DISTRIBUTION_RATES = [
      { level: 1, rate: 0.10 },
      { level: 2, rate: 0.05 },
      { level: 3, rate: 0.02 }
    ];

    const commissions = [];
    const orderAmount = parseFloat(order.actual_price);

    for (const config of DISTRIBUTION_RATES) {
      let inviterId = null;

      if (config.level === 1) inviterId = relation.level1_inviter_id;
      else if (config.level === 2) inviterId = relation.level2_inviter_id;
      else if (config.level === 3) inviterId = relation.level3_inviter_id;

      if (!inviterId) continue;

      const commissionAmount = Math.floor(orderAmount * config.rate * 100) / 100;
      if (commissionAmount <= 0) continue;

      // 记录佣金（状态为待确认）
      await query(
        `INSERT INTO commissions (order_id, user_id, level, rate, amount, status, create_time)
         VALUES (?, ?, ?, ?, ?, 'pending', NOW())`,
        [orderId, inviterId, config.level, config.rate, commissionAmount]
      );

      commissions.push({ level: config.level, amount: commissionAmount });
    }

    // 记录通知日志
    await query(
      `INSERT INTO module_notifications (module, event, order_id, data, status, create_time)
       VALUES ('distribution', 'orderPaid', ?, ?, 'completed', NOW())`,
      [orderId, JSON.stringify({ commissions })]
    );

    console.log(`💰 分销佣金计算: orderId=${orderId}, commissions=${commissions.length}笔`);

    return { module: 'distribution', status: 'completed', commissions };

  } catch (error) {
    console.error('❌ 分销模块通知失败:', error);
    // 记录失败日志
    await query(
      `INSERT INTO module_notifications (module, event, order_id, data, status, error, create_time)
       VALUES ('distribution', 'orderPaid', ?, ?, 'failed', ?, NOW())`,
      [orderId, JSON.stringify(data), error.message]
    );
    throw error;
  }
}

/**
 * 通知用户模块
 */
async function notifyUserModule(orderId, event, data) {
  try {
    const { order } = data;

    // 记录用户消费/订单变动日志
    const actionMap = {
      orderPaid: '消费',
      orderCancelled: '取消',
      orderRefunded: '退款'
    };

    await query(
      `INSERT INTO user_action_logs (user_id, action, target_type, target_id, amount, create_time)
       VALUES (?, ?, 'order', ?, ?, NOW())`,
      [order.user_id, actionMap[event] || event, orderId, order.actual_price || 0]
    );

    // 记录通知日志
    await query(
      `INSERT INTO module_notifications (module, event, order_id, data, status, create_time)
       VALUES ('user', ?, ?, ?, 'completed', NOW())`,
      [event, orderId, JSON.stringify({ userId: order.user_id })]
    );

    return { module: 'user', status: 'completed' };

  } catch (error) {
    console.error('❌ 用户模块通知失败:', error);
    await query(
      `INSERT INTO module_notifications (module, event, order_id, data, status, error, create_time)
       VALUES ('user', ?, ?, ?, 'failed', ?, NOW())`,
      [event, orderId, JSON.stringify(data), error.message]
    );
    throw error;
  }
}

// 获取当前用户ID（从JWT token中获取）
function getUserId(req) {
  return req.user?.id || req.user?.userId;
}

// 获取当前用户角色
function getUserRole(req) {
  return req.user?.role || 'user';
}

// ==================== 获取订单列表 ====================
router.get('/', async (req, res) => {
  try {
    const userId = getUserId(req);
    const userRole = getUserRole(req);
    const { page = 1, pageSize = 10, status = '', keyword = '' } = req.query;

    // 构建查询条件
    let whereClause = '1=1';
    const params = [];

    // 🔐 权限控制：普通用户只能看自己的订单，管理员/商户可以看所有
    if (userRole !== 'admin' && userRole !== 'merchant') {
      whereClause += ' AND user_id = ?';
      params.push(userId);
    }

    if (status) {
      whereClause += ' AND status = ?';
      params.push(status);
    }
    if (keyword) {
      whereClause += ' AND (order_no LIKE ? OR item_name LIKE ?)';
      params.push(`%${keyword}%`, `%${keyword}%`);
    }

    // 查询总数
    const countResult = await query(`SELECT COUNT(*) as total FROM orders WHERE ${whereClause}`, params);
    const total = countResult[0].total;

    // 分页查询
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const list = await query(
      `SELECT id, order_no, user_id, type, item_id, item_name, item_image,
              quantity, unit_price, total_price, actual_price,
              visit_date, contact_name, contact_phone, status,
              pay_time, create_time, update_time
       FROM orders WHERE ${whereClause} ORDER BY create_time DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );

    res.json({ code: 0, data: { list, total } });
  } catch (error) {
    console.error('查询订单失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

// ==================== 获取订单详情 ====================
router.get('/:id', async (req, res) => {
  try {
    const userId = getUserId(req);
    const userRole = getUserRole(req);
    const orderId = req.params.id;

    let sql = 'SELECT * FROM orders WHERE id = ?';
    const params = [orderId];

    // 🔐 非管理员只能查看自己的订单
    if (userRole !== 'admin' && userRole !== 'merchant') {
      sql += ' AND user_id = ?';
      params.push(userId);
    }

    const rows = await query(sql, params);

    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 🔐 敏感信息脱敏（对于非管理员）
    const order = rows[0];
    if (userRole !== 'admin') {
      order.contact_phone = maskPhone(order.contact_phone);
    }

    res.json({ code: 0, data: order });
  } catch (error) {
    console.error('查询订单失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

// ==================== 确认订单（支付） ====================
router.put('/:id/confirm', async (req, res) => {
  try {
    const userId = getUserId(req);
    const userRole = getUserRole(req);
    const orderId = req.params.id;

    // 🔐 先查询订单并验证所有权
    let sql = 'SELECT * FROM orders WHERE id = ?';
    const params = [orderId];

    if (userRole !== 'admin') {
      sql += ' AND user_id = ?';
      params.push(userId);
    }

    const [order] = await query(sql, params);

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 🔐 验证状态转换
    if (!canTransition(order.status, ORDER_STATUS.PAID)) {
      return res.status(400).json({
        code: 400,
        message: `当前状态"${order.status}"不允许进行此操作`
      });
    }

    // 🔐 使用乐观锁防止并发问题
    const result = await query(
      "UPDATE orders SET status = ?, pay_time = NOW(), update_time = NOW() WHERE id = ? AND status = ?",
      [ORDER_STATUS.PAID, orderId, order.status]
    );

    if (result.affectedRows === 0) {
      return res.status(409).json({ code: 409, message: '订单状态已更改，请刷新后重试' });
    }

    // 🔐 Issue 4 Fix: 订单支付成功后通知各模块
    const [updated] = await query('SELECT * FROM orders WHERE id = ?', [orderId]);
    await notifyModules(orderId, 'orderPaid', { order: updated });

    res.json({ code: 0, message: '订单已确认', data: updated });
  } catch (error) {
    console.error('确认订单失败:', error);
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

// ==================== 申请退款 ====================
router.put('/:id/refund', async (req, res) => {
  try {
    const userId = getUserId(req);
    const userRole = getUserRole(req);
    const orderId = req.params.id;
    const { reason } = req.body;

    // 🔐 验证订单所有权
    let sql = 'SELECT * FROM orders WHERE id = ?';
    const params = [orderId];

    if (userRole !== 'admin') {
      sql += ' AND user_id = ?';
      params.push(userId);
    }

    const [order] = await query(sql, params);

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 🔐 验证状态转换
    if (!canTransition(order.status, ORDER_STATUS.REFUNDING)) {
      return res.status(400).json({
        code: 400,
        message: `当前状态"${order.status}"不允许退款`
      });
    }

    // 🔐 创建退款记录
    const refundAmount = order.actual_price;
    await query(
      `INSERT INTO refund_requests (order_id, user_id, amount, reason, status, create_time)
       VALUES (?, ?, ?, ?, 'pending', NOW())`,
      [orderId, userId, refundAmount, reason || '用户申请退款']
    );

    // 🔐 更新订单状态
    await query(
      "UPDATE orders SET status = ?, cancel_reason = ?, update_time = NOW() WHERE id = ? AND status = ?",
      [ORDER_STATUS.REFUNDING, reason || '用户申请退款', orderId, order.status]
    );

    res.json({
      code: 0,
      message: '退款申请已提交，请等待审核',
      data: { refundAmount }
    });
  } catch (error) {
    console.error('申请退款失败:', error);
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

// ==================== 取消订单 ====================
router.put('/:id/cancel', async (req, res) => {
  try {
    const userId = getUserId(req);
    const userRole = getUserRole(req);
    const orderId = req.params.id;
    const { reason } = req.body;

    let sql = 'SELECT * FROM orders WHERE id = ?';
    const params = [orderId];

    if (userRole !== 'admin') {
      sql += ' AND user_id = ?';
      params.push(userId);
    }

    const [order] = await query(sql, params);

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    if (!canTransition(order.status, ORDER_STATUS.CANCELLED)) {
      return res.status(400).json({
        code: 400,
        message: `当前状态"${order.status}"不允许取消`
      });
    }

    const result = await query(
      "UPDATE orders SET status = ?, cancel_reason = ?, cancel_time = NOW(), update_time = NOW() WHERE id = ? AND status = ?",
      [ORDER_STATUS.CANCELLED, reason || '用户取消', orderId, order.status]
    );

    if (result.affectedRows === 0) {
      return res.status(409).json({ code: 409, message: '订单状态已更改，请刷新后重试' });
    }

    // 🔐 Issue 4 Fix: 订单取消后通知各模块
    await notifyModules(orderId, 'orderCancelled', { order });

    res.json({ code: 0, message: '订单已取消' });
  } catch (error) {
    console.error('取消订单失败:', error);
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

// ==================== 删除订单 ====================
router.delete('/:id', async (req, res) => {
  try {
    const userId = getUserId(req);
    const userRole = getUserRole(req);
    const orderId = req.params.id;

    let sql = 'SELECT * FROM orders WHERE id = ?';
    const params = [orderId];

    if (userRole !== 'admin') {
      sql += ' AND user_id = ?';
      params.push(userId);
    }

    const [order] = await query(sql, params);

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 🔐 只能删除终态订单（已取消、已退款）
    if (!['cancelled', 'refunded', 'pending'].includes(order.status)) {
      return res.status(400).json({
        code: 400,
        message: '只能删除已取消或待支付的订单'
      });
    }

    await query('DELETE FROM orders WHERE id = ?', [orderId]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除订单失败:', error);
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

// ==================== 创建订单 ====================
router.post('/create', async (req, res) => {
  try {
    const userId = getUserId(req);
    const {
      type, itemId, itemName, itemImage,
      quantity, unitPrice, totalPrice,
      visitDate, contactName, contactPhone,
      remark, couponId
    } = req.body;

    // 参数校验
    if (!type || !itemId || !itemName || !quantity || !unitPrice || !totalPrice) {
      return res.status(400).json({ code: 400, message: '缺少必要参数' });
    }

    if (!contactName || !contactPhone) {
      return res.status(400).json({ code: 400, message: '请填写联系人信息' });
    }

    // 生成订单号
    const orderNo = 'ORD' + Date.now() + Math.random().toString(36).substr(2, 6).toUpperCase();

    // 生成核销码
    const verifyCode = 'ALP' + Math.random().toString(36).substr(2, 6).toUpperCase();

    const [result] = await query(
      `INSERT INTO orders
       (order_no, user_id, type, item_id, item_name, item_image,
        quantity, unit_price, total_price, actual_price,
        visit_date, contact_name, contact_phone, remark,
        coupon_id, status, verify_code, create_time)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?, NOW())`,
      [orderNo, userId, type, itemId, itemName, itemImage || '',
       quantity, unitPrice, totalPrice, totalPrice,
       visitDate || null, contactName, contactPhone, remark || '',
       couponId || null, verifyCode]
    );

    const [order] = await query('SELECT * FROM orders WHERE id = ?', [result.insertId]);

    res.json({ code: 0, message: '订单创建成功', data: order });
  } catch (error) {
    console.error('创建订单失败:', error);
    res.status(500).json({ code: 500, message: '创建订单失败' });
  }
});

// ==================== 订单超时自动取消（Cron 可靠调用）====================
/**
 * POST /api/orders/cron-timeout
 * 定时任务：自动取消超时的待支付订单
 * 🔐 仅限内网或管理员调用，建议通过服务器 cron 定期触发
 *
 * 调用频率建议：每 5 分钟一次
 * 超时阈值：30 分钟（可通过配置调整）
 */
router.post('/cron-timeout', async (req, res) => {
  try {
    const TIMEOUT_MINUTES = parseInt(req.body.timeoutMinutes) || 30;

    // 查询超时的待支付订单
    const [timeoutOrders] = await query(
      `SELECT id, order_no, status, TIMESTAMPDIFF(MINUTE, create_time, NOW()) as age_minutes
       FROM orders
       WHERE status = 'pending'
         AND create_time < DATE_SUB(NOW(), INTERVAL ? MINUTE)`,
      [TIMEOUT_MINUTES]
    );

    if (!timeoutOrders || timeoutOrders.length === 0) {
      return res.json({ code: 0, message: '无超时订单', data: { cancelledCount: 0 } });
    }

    const orderIds = timeoutOrders.map(o => o.id);

    // 批量更新为已取消状态（使用 IN 提高效率）
    const [updateResult] = await query(
      `UPDATE orders
       SET status = ?, cancel_reason = ?, cancel_time = NOW(), update_time = NOW()
       WHERE id IN (${orderIds.map(() => '?').join(',')})`,
      ['cancelled', '支付超时自动取消', ...orderIds]
    );

    console.log(`🔁 订单超时处理: 共 ${timeoutOrders.length} 笔超时订单被取消, 影响行数: ${updateResult.affectedRows}`);

    res.json({
      code: 0,
      message: `已处理 ${timeoutOrders.length} 笔超时订单`,
      data: {
        cancelledCount: timeoutOrders.length,
        orderIds: orderIds,
        timeoutMinutes: TIMEOUT_MINUTES
      }
    });

  } catch (error) {
    console.error('订单超时处理失败:', error);
    res.status(500).json({ code: 500, message: '超时处理失败' });
  }
});

module.exports = router;
