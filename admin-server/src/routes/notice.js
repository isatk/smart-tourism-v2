/**
 * 系统通知路由
 * /api/notice/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/notice/ - 通知列表
router.get('/', async (req, res) => {
  try {
    const { type, status, page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    let where = 'WHERE 1=1';
    const params = [];
    
    // 公开接口只显示已发布通知
    if (status === undefined) {
      where += ' AND status = 1';
    } else {
      where += ' AND status = ?';
      params.push(status);
    }
    
    if (type) {
      where += ' AND type = ?';
      params.push(type);
    }
    
    const rows = await query(
      `SELECT id, title, content, type, cover, link_type, link_value, target, publish_time, create_time 
       FROM notices ${where} 
       ORDER BY publish_time DESC, id DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    rows.forEach(r => {
      if (r.cover_images && typeof r.cover_images === 'string') {
        try { r.cover_images = JSON.parse(r.cover_images); } catch { r.cover_images = []; }
      }
    });
    
    const totalResult = await query(
      `SELECT COUNT(*) as total FROM notices ${where}`,
      params
    );
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取通知列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/notice/:id - 通知详情
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const rows = await query('SELECT * FROM notices WHERE id = ?', [id]);
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '通知不存在' });
    }
    
    if (rows[0].target_ids && typeof rows[0].target_ids === 'string') {
      try { rows[0].target_ids = JSON.parse(rows[0].target_ids); } catch { rows[0].target_ids = null; }
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取通知详情失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/notice/ - 创建通知
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { title, content, type, cover, link_type, link_value, target, target_ids, status, publish_time, end_time } = req.body;
    
    if (!title) {
      return res.status(400).json({ code: 400, message: '标题不能为空' });
    }
    
    const targetIdsJson = target_ids ? JSON.stringify(target_ids) : null;
    
    // 如果设为发布且未指定发布时间，使用当前时间
    const publishTime = (status === 1 && !publish_time) ? new Date() : (publish_time || null);
    
    const result = await query(
      `INSERT INTO notices (title, content, type, cover, link_type, link_value, target, target_ids, status, publish_time, end_time, create_time, update_time) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())`,
      [title, content || '', type || 'system', cover || '', link_type || '', link_value || '', target || 'all', targetIdsJson, status !== undefined ? status : 0, publishTime, end_time || null]
    );
    
    const rows = await query('SELECT * FROM notices WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '创建成功', data: rows[0] });
  } catch (error) {
    console.error('创建通知失败:', error);
    res.status(500).json({ code: 500, message: '创建失败' });
  }
});

// PUT /api/notice/:id - 更新通知
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { title, content, type, cover, link_type, link_value, target, target_ids, status, publish_time, end_time } = req.body;
    
    const targetIdsJson = target_ids ? JSON.stringify(target_ids) : null;
    
    await query(
      `UPDATE notices 
       SET title=?, content=?, type=?, cover=?, link_type=?, link_value=?, target=?, target_ids=?, status=?, publish_time=?, end_time=?, update_time=NOW() 
       WHERE id=?`,
      [title || '', content || '', type || 'system', cover || '', link_type || '', link_value || '', target || 'all', targetIdsJson, status !== undefined ? status : 0, publish_time || null, end_time || null, id]
    );
    
    const rows = await query('SELECT * FROM notices WHERE id = ?', [id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新通知失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/notice/:id - 删除通知
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM notices WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除通知失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

// POST /api/notice/:id/publish - 发布通知
router.post('/:id/publish', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    
    await query(
      'UPDATE notices SET status = 1, publish_time = NOW(), update_time = NOW() WHERE id = ?',
      [id]
    );
    
    const rows = await query('SELECT * FROM notices WHERE id = ?', [id]);
    res.json({ code: 0, message: '发布成功', data: rows[0] });
  } catch (error) {
    console.error('发布通知失败:', error);
    res.status(500).json({ code: 500, message: '发布失败' });
  }
});

module.exports = router;
