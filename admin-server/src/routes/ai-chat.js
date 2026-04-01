/**
 * AI聊天接口
 * /api/ai/*
 */
const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();

/**
 * POST /api/ai/chat
 * AI智能对话接口
 * 🔐 需要用户登录
 */
router.post('/chat', authMiddleware, async (req, res) => {
  const { message, context } = req.body;
  const userId = req.user.id;

  // 参数校验
  if (!message || typeof message !== 'string') {
    return res.status(400).json({ code: 400, message: '消息不能为空' });
  }

  if (message.length > 1000) {
    return res.status(400).json({ code: 400, message: '消息内容过长，请控制在1000字以内' });
  }

  try {
    // 记录对话日志
    await query(
      `INSERT INTO ai_chat_logs (user_id, message, message_role, create_time)
       VALUES (?, ?, 'user', NOW())`,
      [userId, message.substring(0, 500)]
    );

    // TODO: 这里对接真实AI服务（如GPT、Claude、文心一言等）
    // 目前返回模拟响应，实际部署时替换为真实AI调用

    const responses = [
      '您好！关于这个景点，我建议您可以先了解一下它的历史文化背景。',
      '根据您的偏好，我推荐您体验一下当地的特色美食。',
      '这个季节建议您带上外套，早晚温差较大。',
      '景区内有很多特色项目，建议您提前规划好时间。',
      '北京有很多著名的历史遗迹，您最感兴趣的是哪类景点呢？',
      '如果您需要语音讲解服务，可以在景区内扫描二维码获取。',
      '建议您提前在平台预订门票，可以节省现场排队时间。'
    ];

    const randomResponse = responses[Math.floor(Math.random() * responses.length)];

    // 记录AI响应
    await query(
      `INSERT INTO ai_chat_logs (user_id, message, message_role, create_time)
       VALUES (?, ?, 'assistant', NOW())`,
      [userId, randomResponse]
    );

    res.json({
      code: 0,
      data: {
        message: randomResponse,
        timestamp: new Date().toISOString()
      }
    });

  } catch (e) {
    console.error('AI聊天服务异常:', e);
    res.status(500).json({ code: 500, message: 'AI服务异常，请稍后再试' });
  }
});

/**
 * GET /api/ai/history
 * 获取对话历史
 */
router.get('/history', authMiddleware, async (req, res) => {
  const userId = req.user.id;
  const { page = 1, pageSize = 20 } = req.query;

  try {
    const offset = (parseInt(page) - 1) * parseInt(pageSize);

    const logs = await query(
      `SELECT id, message, message_role, create_time
       FROM ai_chat_logs
       WHERE user_id = ?
       ORDER BY create_time DESC
       LIMIT ? OFFSET ?`,
      [userId, parseInt(pageSize), offset]
    );

    const totalResult = await query(
      'SELECT COUNT(*) as total FROM ai_chat_logs WHERE user_id = ?',
      [userId]
    );

    res.json({
      code: 0,
      data: {
        list: logs,
        total: totalResult[0].total
      }
    });

  } catch (e) {
    console.error('获取对话历史失败:', e);
    res.status(500).json({ code: 500, message: '获取历史记录失败' });
  }
});

/**
 * DELETE /api/ai/history
 * 清空对话历史
 */
router.delete('/history', authMiddleware, async (req, res) => {
  const userId = req.user.id;

  try {
    await query('DELETE FROM ai_chat_logs WHERE user_id = ?', [userId]);

    res.json({ code: 0, message: '对话历史已清空' });

  } catch (e) {
    console.error('清空对话历史失败:', e);
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

module.exports = router;
