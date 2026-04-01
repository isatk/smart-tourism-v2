/**
 * 分销佣金模块
 * 🔐 Issue 4 Fix: 添加完整的分销佣金计算和发放逻辑
 */

const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();

// ==================== 分销配置 ====================

// 分销层级配置
const DISTRIBUTION_LEVELS = [
  { level: 1, name: '一级分销', rate: 0.10 },  // 10%
  { level: 2, name: '二级分销', rate: 0.05 },  // 5%
  { level: 3, name: '三级分销', rate: 0.02 }   // 2%
];

// 分销状态
const COMMISSION_STATUS = {
  PENDING: 'pending',     // 待确认
  CONFIRMED: 'confirmed', // 已确认
  WITHDRAWN: 'withdrawn', // 已提现
  FROZEN: 'frozen',       // 已冻结
  CANCELLED: 'cancelled'  // 已取消
};

// 分销关系状态
const RELATION_STATUS = {
  ACTIVE: 'active',
  INACTIVE: 'inactive',
  CANCELLED: 'cancelled'
};

// ==================== 分销关系 ====================

/**
 * POST /api/distribution/bind
 * 绑定上下级分销关系
 */
router.post('/bind', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;
    const { inviterCode } = req.body;

    if (!inviterCode) {
      return res.status(400).json({ code: 400, message: '请提供邀请码' });
    }

    // 查询邀请人
    const [inviter] = await query(
      'SELECT id, username, nickname FROM users WHERE invite_code = ? AND status = 1 LIMIT 1',
      [inviterCode]
    );

    if (!inviter) {
      return res.status(404).json({ code: 404, message: '邀请码无效' });
    }

    if (inviter.id === userId) {
      return res.status(400).json({ code: 400, message: '不能绑定自己为邀请人' });
    }

    // 查询用户是否已有邀请人
    const [existingRelation] = await query(
      'SELECT id FROM distribution_relations WHERE user_id = ?',
      [userId]
    );

    if (existingRelation) {
      return res.status(400).json({ code: 400, message: '您已经有邀请人，不能重复绑定' });
    }

    // 查找多级上级
    let level1InviterId = inviter.id;
    let level2InviterId = null;
    let level3InviterId = null;

    const [level1Relation] = await query(
      'SELECT * FROM distribution_relations WHERE user_id = ?',
      [inviter.id]
    );

    if (level1Relation) {
      level2InviterId = level1Relation.inviter_id;

      const [level2Relation] = await query(
        'SELECT * FROM distribution_relations WHERE user_id = ?',
        [level1Relation.inviter_id]
      );

      if (level2Relation) {
        level3InviterId = level2Relation.inviter_id;
      }
    }

    // 创建分销关系
    await query(
      `INSERT INTO distribution_relations (user_id, inviter_id, level1_inviter_id, level2_inviter_id, level3_inviter_id, status, create_time)
       VALUES (?, ?, ?, ?, ?, ?, NOW())`,
      [userId, inviter.id, level1InviterId, level2InviterId, level3InviterId, RELATION_STATUS.ACTIVE]
    );

    console.log(`✅ 分销关系绑定: 用户${userId} -> 邀请人${inviter.id}`);

    res.json({
      code: 0,
      message: '绑定邀请人成功',
      data: {
        inviterName: inviter.nickname || inviter.username
      }
    });

  } catch (error) {
    console.error('绑定分销关系失败:', error);
    res.status(500).json({ code: 500, message: '绑定失败，请稍后重试' });
  }
});

/**
 * GET /api/distribution/relation
 * 获取我的分销关系
 */
router.get('/relation', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;

    // 查询我的邀请人
    const [relation] = await query(
      `SELECT dr.*,
              u1.nickname as level1_name, u1.phone as level1_phone,
              u2.nickname as level2_name, u2.phone as level2_phone,
              u3.nickname as level3_name, u3.phone as level3_phone
       FROM distribution_relations dr
       LEFT JOIN users u1 ON dr.level1_inviter_id = u1.id
       LEFT JOIN users u2 ON dr.level2_inviter_id = u2.id
       LEFT JOIN users u3 ON dr.level3_inviter_id = u3.id
       WHERE dr.user_id = ?`,
      [userId]
    );

    if (!relation) {
      return res.json({
        code: 0,
        data: {
          hasInviter: false,
          inviter: null,
          levels: []
        }
      });
    }

    // 查询我的下线
    const [myTeam] = await query(
      `SELECT u.id, u.nickname, u.phone, u.create_time,
              dr.create_time as bind_time
       FROM distribution_relations dr
       JOIN users u ON dr.user_id = u.id
       WHERE dr.inviter_id = ?
       ORDER BY dr.create_time DESC
       LIMIT 100`,
      [userId]
    );

    res.json({
      code: 0,
      data: {
        hasInviter: true,
        inviter: {
          id: relation.level1_inviter_id,
          name: relation.level1_name,
          phone: maskPhone(relation.level1_phone)
        },
        levels: [
          { level: 1, count: myTeam.length, name: '一级下线' },
          { level: 2, count: 0, name: '二级下线' },
          { level: 3, count: 0, name: '三级下线' }
        ],
        myTeam: myTeam.map(m => ({
          id: m.id,
          name: m.nickname,
          phone: maskPhone(m.phone),
          bindTime: m.bind_time
        }))
      }
    });

  } catch (error) {
    console.error('获取分销关系失败:', error);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

// ==================== 佣金计算 ====================

/**
 * POST /api/distribution/calculate
 * 计算订单佣金（订单支付成功后调用）
 * 🔐 内部接口，仅系统调用
 */
router.post('/calculate', authMiddleware, async (req, res) => {
  try {
    const operatorId = req.user.id;
    const { orderId } = req.body;

    if (!orderId) {
      return res.status(400).json({ code: 400, message: '订单ID不能为空' });
    }

    // 仅管理员或系统可以调用
    if (req.user.role !== 'admin') {
      return res.status(403).json({ code: 403, message: '无权操作' });
    }

    // 查询订单
    const [order] = await query(
      'SELECT * FROM orders WHERE id = ? AND status = ?',
      [orderId, 'paid']
    );

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在或状态不正确' });
    }

    // 查询是否已有佣金记录
    const [existingCommission] = await query(
      'SELECT id FROM commissions WHERE order_id = ?',
      [orderId]
    );

    if (existingCommission) {
      return res.status(400).json({ code: 400, message: '该订单已计算过佣金' });
    }

    // 查询购买者的分销关系
    const [relation] = await query(
      'SELECT * FROM distribution_relations WHERE user_id = ? AND status = ?',
      [order.user_id, RELATION_STATUS.ACTIVE]
    );

    if (!relation) {
      return res.json({ code: 0, message: '无分销关系，不计算佣金' });
    }

    const orderAmount = parseFloat(order.actual_price);
    const commissions = [];

    // 计算各级佣金
    for (const config of DISTRIBUTION_LEVELS) {
      let inviterId = null;

      if (config.level === 1) {
        inviterId = relation.level1_inviter_id;
      } else if (config.level === 2) {
        inviterId = relation.level2_inviter_id;
      } else if (config.level === 3) {
        inviterId = relation.level3_inviter_id;
      }

      if (!inviterId) continue;

      // 计算佣金金额（保留2位小数）
      const commissionAmount = Math.floor(orderAmount * config.rate * 100) / 100;

      if (commissionAmount <= 0) continue;

      // 创建佣金记录
      const [result] = await query(
        `INSERT INTO commissions (order_id, user_id, level, rate, amount, status, create_time)
         VALUES (?, ?, ?, ?, ?, ?, NOW())`,
        [orderId, inviterId, config.level, config.rate, commissionAmount, COMMISSION_STATUS.PENDING]
      );

      commissions.push({
        id: result.insertId,
        userId: inviterId,
        level: config.level,
        amount: commissionAmount
      });

      console.log(`💰 佣金计算: 订单${orderId}, 第${config.level}级, 金额${commissionAmount}`);
    }

    res.json({
      code: 0,
      message: `成功计算${commissions.length}笔佣金`,
      data: {
        orderId,
        commissions
      }
    });

  } catch (error) {
    console.error('计算佣金失败:', error);
    res.status(500).json({ code: 500, message: '计算失败' });
  }
});

// ==================== 佣金查询 ====================

/**
 * GET /api/distribution/commissions
 * 获取我的佣金列表
 */
router.get('/commissions', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;
    const { status, page = 1, pageSize = 20 } = req.query;

    let whereClause = 'c.user_id = ?';
    const params = [userId];

    if (status) {
      whereClause += ' AND c.status = ?';
      params.push(status);
    }

    // 查询总数
    const [countResult] = await query(
      `SELECT COUNT(*) as total, SUM(c.amount) as total_amount
       FROM commissions c
       WHERE ${whereClause}`,
      params
    );

    // 分页查询
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const [commissions] = await query(
      `SELECT c.*, o.order_no, o.item_name, o.type as order_type
       FROM commissions c
       LEFT JOIN orders o ON c.order_id = o.id
       WHERE ${whereClause}
       ORDER BY c.create_time DESC
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );

    // 统计各状态佣金
    const [stats] = await query(
      `SELECT status, COUNT(*) as count, SUM(amount) as total
       FROM commissions WHERE user_id = ?
       GROUP BY status`,
      [userId]
    );

    const statsMap = {};
    let totalPending = 0;
    let totalConfirmed = 0;

    for (const s of stats) {
      statsMap[s.status] = { count: s.count, total: parseFloat(s.total || 0) };
      if (s.status === COMMISSION_STATUS.PENDING) totalPending += parseFloat(s.total || 0);
      if (s.status === COMMISSION_STATUS.CONFIRMED) totalConfirmed += parseFloat(s.total || 0);
    }

    res.json({
      code: 0,
      data: {
        list: commissions.map(c => ({
          id: c.id,
          orderId: c.order_id,
          orderNo: c.order_no,
          itemName: c.item_name,
          level: c.level,
          levelName: DISTRIBUTION_LEVELS.find(l => l.level === c.level)?.name || '未知',
          rate: c.rate,
          amount: c.amount,
          status: c.status,
          statusText: getStatusText(c.status),
          createTime: c.create_time
        })),
        stats: {
          pending: { count: statsMap[COMMISSION_STATUS.PENDING]?.count || 0, amount: totalPending },
          confirmed: { count: statsMap[COMMISSION_STATUS.CONFIRMED]?.count || 0, amount: totalConfirmed },
          withdrawn: { count: statsMap[COMMISSION_STATUS.WITHDRAWN]?.count || 0, amount: statsMap[COMMISSION_STATUS.WITHDRAWN]?.total || 0 }
        },
        total: countResult.total,
        page: parseInt(page),
        pageSize: parseInt(pageSize)
      }
    });

  } catch (error) {
    console.error('查询佣金失败:', error);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

/**
 * GET /api/distribution/summary
 * 获取佣金汇总
 */
router.get('/summary', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;

    const [summary] = await query(
      `SELECT
         COUNT(*) as total_count,
         SUM(CASE WHEN status = 'pending' THEN amount ELSE 0 END) as pending_amount,
         SUM(CASE WHEN status = 'confirmed' THEN amount ELSE 0 END) as confirmed_amount,
         SUM(CASE WHEN status = 'withdrawn' THEN amount ELSE 0 END) as withdrawn_amount,
         SUM(amount) as total_amount
       FROM commissions WHERE user_id = ?`,
      [userId]
    );

    res.json({
      code: 0,
      data: {
        totalCount: summary.total_count || 0,
        pendingAmount: parseFloat(summary.pending_amount || 0),
        confirmedAmount: parseFloat(summary.confirmed_amount || 0),
        withdrawnAmount: parseFloat(summary.withdrawn_amount || 0),
        totalAmount: parseFloat(summary.total_amount || 0),
        // 可提现金额 = 已确认佣金
        withdrawableAmount: parseFloat(summary.confirmed_amount || 0)
      }
    });

  } catch (error) {
    console.error('获取佣金汇总失败:', error);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

// ==================== 佣金提现 ====================

/**
 * POST /api/distribution/withdraw
 * 申请佣金提现
 */
router.post('/withdraw', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;
    const { amount, withdrawType = 'alipay' } = req.body;

    // 参数校验
    if (!amount || amount <= 0) {
      return res.status(400).json({ code: 400, message: '请输入正确的提现金额' });
    }

    const withdrawAmount = parseFloat(amount);

    // 查询可提现佣金
    const [summary] = await query(
      `SELECT SUM(amount) as withdrawable
       FROM commissions
       WHERE user_id = ? AND status = ?`,
      [userId, COMMISSION_STATUS.CONFIRMED]
    );

    const withdrawable = parseFloat(summary.withdrawable || 0);

    if (withdrawable < withdrawAmount) {
      return res.status(400).json({
        code: 400,
        message: `可提现金额不足，当前可提现${withdrawable.toFixed(2)}元`
      });
    }

    // 最低提现额度
    const MIN_WITHDRAW = 100;
    if (withdrawAmount < MIN_WITHDRAW) {
      return res.status(400).json({ code: 400, message: `最低提现${MIN_WITHDRAW}元` });
    }

    // 获取用户信息
    const [user] = await query(
      'SELECT id, nickname, phone FROM users WHERE id = ?',
      [userId]
    );

    if (!user) {
      return res.status(404).json({ code: 404, message: '用户不存在' });
    }

    // 创建提现记录
    const [result] = await query(
      `INSERT INTO commission_withdrawals (user_id, amount, status, apply_time, create_time)
       VALUES (?, ?, 'pending', NOW(), NOW())`,
      [userId, withdrawAmount]
    );

    // 更新佣金状态为提现中
    await query(
      `UPDATE commissions
       SET status = 'withdrawing'
       WHERE user_id = ? AND status = 'confirmed'
       ORDER BY create_time ASC
       LIMIT ?`,
      [userId, Math.ceil(withdrawAmount)] // 假设每笔佣金至少1元
    );

    console.log(`💸 佣金提现申请: 用户${userId}, 金额${withdrawAmount}`);

    res.json({
      code: 0,
      message: '提现申请已提交',
      data: {
        withdrawalId: result.insertId,
        amount: withdrawAmount,
        status: 'pending'
      }
    });

  } catch (error) {
    console.error('申请提现失败:', error);
    res.status(500).json({ code: 500, message: '申请失败，请稍后重试' });
  }
});

// ==================== 退款佣金扣回 ====================

/**
 * POST /api/distribution/refund
 * 订单退款时扣回佣金
 * 🔐 内部接口，订单退款时系统调用
 */
router.post('/refund', authMiddleware, async (req, res) => {
  try {
    const { orderId } = req.body;

    if (!orderId) {
      return res.status(400).json({ code: 400, message: '订单ID不能为空' });
    }

    // 仅管理员可调用
    if (req.user.role !== 'admin') {
      return res.status(403).json({ code: 403, message: '无权操作' });
    }

    // 查询该订单的佣金记录
    const [commissions] = await query(
      'SELECT * FROM commissions WHERE order_id = ?',
      [orderId]
    );

    if (commissions.length === 0) {
      return res.json({ code: 0, message: '无佣金记录' });
    }

    let refundedCount = 0;

    for (const commission of commissions) {
      if (commission.status === COMMISSION_STATUS.WITHDRAWN) {
        // 已提现的佣金需要追回
        await query(
          `UPDATE commissions SET status = ?, remark = ? WHERE id = ?`,
          [COMMISSION_STATUS.CANCELLED, `订单退款追回: 订单${orderId}`, commission.id]
        );

        // 记录追偿日志
        await query(
          `INSERT INTO commission_recovery_log (commission_id, order_id, user_id, amount, reason, create_time)
           VALUES (?, ?, ?, ?, ?, NOW())`,
          [commission.id, orderId, commission.user_id, commission.amount, '订单退款']
        );

        console.log(`⚠️ 佣金追回: 佣金${commission.id}, 金额${commission.amount}`);
      } else if (commission.status === COMMISSION_STATUS.PENDING || commission.status === COMMISSION_STATUS.CONFIRMED) {
        // 未提现的佣金直接取消
        await query(
          `UPDATE commissions SET status = ? WHERE id = ?`,
          [COMMISSION_STATUS.CANCELLED, commission.id]
        );
      }

      refundedCount++;
    }

    res.json({
      code: 0,
      message: `已处理${refundedCount}笔佣金`,
      data: { refundedCount }
    });

  } catch (error) {
    console.error('佣金退款处理失败:', error);
    res.status(500).json({ code: 500, message: '处理失败' });
  }
});

// ==================== 辅助函数 ====================

function getStatusText(status) {
  const map = {
    'pending': '待确认',
    'confirmed': '已确认',
    'withdrawn': '已提现',
    'withdrawing': '提现中',
    'frozen': '已冻结',
    'cancelled': '已取消'
  };
  return map[status] || status;
}

function maskPhone(phone) {
  if (!phone || phone.length < 11) return phone;
  return phone.substring(0, 3) + '****' + phone.substring(7);
}

module.exports = router;
