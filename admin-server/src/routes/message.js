/**
 * 用户消息路由
 * /api/message/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/message/ - 消息列表（需登录）
router.get('/', async (req, res) => {
  try {
    const { user_id, type, is_read, page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    if (!user_id) {
      return res.status(400).json({ code: 400, message: 'user_id不能为空' });
    }
    
    let where = 'WHERE user_id = ?';
    const params = [user_id];
    
    if (type) {
      where += ' AND type = ?';
      params.push(type);
    }
    
    if (is_read !== undefined) {
      where += ' AND is_read = ?';
      params.push(is_read);
    }
    
    const rows = await query(
      `SELECT id, user_id, type, title, content, data, is_read, read_time, create_time 
       FROM messages ${where} 
       ORDER BY create_time DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    rows.forEach(r => {
      if (r.data && typeof r.data === 'string') {
        try { r.data = JSON.parse(r.data); } catch { r.data = null; }
      }
    });
    
    const totalResult = await query(
      `SELECT COUNT(*) as total FROM messages ${where}`,
      params
    );
    
    // 未读消息数量
    const unreadResult = await query(
      'SELECT COUNT(*) as count FROM messages WHERE user_id = ? AND is_read = 0',
      [user_id]
    );
    
    res.json({ code: 0, data: { 
      list: rows, 
      total: totalResult[0].total,
      unread: unreadResult[0].count
    }});
  } catch (error) {
    console.error('获取消息列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/message/:id - 消息详情
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { user_id } = req.query;
    
    let sql = 'SELECT * FROM messages WHERE id = ?';
    const params = [id];
    
    if (user_id) {
      sql += ' AND user_id = ?';
      params.push(user_id);
    }
    
    const rows = await query(sql, params);
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '消息不存在' });
    }
    
    // 标记为已读
    await query('UPDATE messages SET is_read = 1, read_time = NOW() WHERE id = ? AND is_read = 0', [id]);
    
    if (rows[0].data && typeof rows[0].data === 'string') {
      try { rows[0].data = JSON.parse(rows[0].data); } catch { rows[0].data = null; }
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取消息详情失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/message/ - 创建消息
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { user_id, type, title, content, data } = req.body;
    
    if (!user_id || !title) {
      return res.status(400).json({ code: 400, message: '用户ID和标题不能为空' });
    }
    
    const dataJson = data ? JSON.stringify(data) : null;
    
    const result = await query(
      `INSERT INTO messages (user_id, type, title, content, data, is_read, create_time) 
       VALUES (?, ?, ?, ?, ?, 0, NOW())`,
      [user_id, type || 'system', title, content || '', dataJson]
    );
    
    const rows = await query('SELECT * FROM messages WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '发送成功', data: rows[0] });
  } catch (error) {
    console.error('创建消息失败:', error);
    res.status(500).json({ code: 500, message: '创建失败' });
  }
});

// POST /api/message/batch - 批量发送消息
router.post('/batch', authMiddleware, async (req, res) => {
  try {
    const { user_ids, type, title, content, data } = req.body;
    
    if (!user_ids || !Array.isArray(user_ids) || user_ids.length === 0 || !title) {
      return res.status(400).json({ code: 400, message: '用户ID列表和标题不能为空' });
    }
    
    const dataJson = data ? JSON.stringify(data) : null;
    const msgType = type || 'system';
    
    const values = user_ids.map(uid => `(${uid}, '${msgType}', '${title.replace(/'/g, "\\'")}', '${(content || '').replace(/'/g, "\\'")}', ${dataJson ? `'${dataJson}'` : null}, 0, NOW())`).join(',');
    
    await query(
      `INSERT INTO messages (user_id, type, title, content, data, is_read, create_time) VALUES ${values}`,
      []
    );
    
    res.json({ code: 0, message: `已向${user_ids.length}位用户发送消息` });
  } catch (error) {
    console.error('批量发送消息失败:', error);
    res.status(500).json({ code: 500, message: '发送失败' });
  }
});

// PUT /api/message/read - 批量标记已读
router.put('/read', async (req, res) => {
  try {
    const { user_id, message_ids } = req.body;
    
    if (!user_id) {
      return res.status(400).json({ code: 400, message: 'user_id不能为空' });
    }
    
    if (message_ids && Array.isArray(message_ids) && message_ids.length > 0) {
      const ids = message_ids.join(',');
      await query(
        `UPDATE messages SET is_read = 1, read_time = NOW() WHERE user_id = ? AND id IN (${ids})`,
        [user_id]
      );
    } else {
      // 全部标记已读
      await query(
        'UPDATE messages SET is_read = 1, read_time = NOW() WHERE user_id = ? AND is_read = 0',
        [user_id]
      );
    }
    
    res.json({ code: 0, message: '已标记为已读' });
  } catch (error) {
    console.error('标记已读失败:', error);
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

// DELETE /api/message/:id - 删除消息
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { user_id } = req.query;
    
    if (!user_id) {
      return res.status(400).json({ code: 400, message: 'user_id不能为空' });
    }
    
    await query('DELETE FROM messages WHERE id = ? AND user_id = ?', [id, user_id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除消息失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

// GET /api/message/unread - 获取未读消息数量
router.get('/unread/count', async (req, res) => {
  try {
    const { user_id } = req.query;
    
    if (!user_id) {
      return res.status(400).json({ code: 400, message: 'user_id不能为空' });
    }
    
    const result = await query(
      'SELECT COUNT(*) as count FROM messages WHERE user_id = ? AND is_read = 0',
      [user_id]
    );
    
    res.json({ code: 0, data: { count: result[0].count } });
  } catch (error) {
    console.error('获取未读数量失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

module.exports = router;
