/**
 * 智能导览路线路由
 * /api/guide/routes/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/guide/routes/ - 导览路线列表
router.get('/', async (req, res) => {
  try {
    const { difficulty, page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    let where = 'WHERE status = 1';
    const params = [];
    
    if (difficulty) {
      where += ' AND difficulty = ?';
      params.push(difficulty);
    }
    
    const rows = await query(
      `SELECT id, name, description, cover, distance, duration, difficulty, suitable_for, sort, create_time 
       FROM guide_routes ${where} 
       ORDER BY sort ASC, id DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    rows.forEach(r => {
      if (r.cover_images && typeof r.cover_images === 'string') {
        try { r.cover_images = JSON.parse(r.cover_images); } catch { r.cover_images = []; }
      }
    });
    
    const totalResult = await query(
      `SELECT COUNT(*) as total FROM guide_routes ${where}`,
      params
    );
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取导览路线列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/guide/routes/:id - 导览路线详情
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const rows = await query('SELECT * FROM guide_routes WHERE id = ?', [id]);
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '路线不存在' });
    }
    
    // 解析JSON字段
    if (rows[0].spots && typeof rows[0].spots === 'string') {
      try { rows[0].spots = JSON.parse(rows[0].spots); } catch { rows[0].spots = []; }
    }
    if (rows[0].cover_images && typeof rows[0].cover_images === 'string') {
      try { rows[0].cover_images = JSON.parse(rows[0].cover_images); } catch { rows[0].cover_images = []; }
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取导览路线详情失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/guide/routes/ - 创建导览路线
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { name, description, cover, distance, duration, difficulty, suitable_for, spots, cover_images, tips, sort, status } = req.body;
    
    if (!name) {
      return res.status(400).json({ code: 400, message: '路线名称不能为空' });
    }
    
    const spotsJson = spots ? JSON.stringify(spots) : null;
    const coverImagesJson = cover_images ? JSON.stringify(cover_images) : null;
    
    const result = await query(
      `INSERT INTO guide_routes (name, description, cover, distance, duration, difficulty, suitable_for, spots, cover_images, tips, sort, status, create_time, update_time) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())`,
      [name, description || '', cover || '', distance || 0, duration || 0, difficulty || 'easy', suitable_for || '', spotsJson, coverImagesJson, tips || '', sort || 0, status !== undefined ? status : 1]
    );
    
    const rows = await query('SELECT * FROM guide_routes WHERE id = ?', [result.insertId]);
    if (rows[0].spots && typeof rows[0].spots === 'string') {
      try { rows[0].spots = JSON.parse(rows[0].spots); } catch { rows[0].spots = []; }
    }
    if (rows[0].cover_images && typeof rows[0].cover_images === 'string') {
      try { rows[0].cover_images = JSON.parse(rows[0].cover_images); } catch { rows[0].cover_images = []; }
    }
    
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('创建导览路线失败:', error);
    res.status(500).json({ code: 500, message: '创建失败' });
  }
});

// PUT /api/guide/routes/:id - 更新导览路线
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { name, description, cover, distance, duration, difficulty, suitable_for, spots, cover_images, tips, sort, status } = req.body;
    
    const spotsJson = spots ? JSON.stringify(spots) : null;
    const coverImagesJson = cover_images ? JSON.stringify(cover_images) : null;
    
    await query(
      `UPDATE guide_routes 
       SET name=?, description=?, cover=?, distance=?, duration=?, difficulty=?, suitable_for=?, spots=?, cover_images=?, tips=?, sort=?, status=?, update_time=NOW() 
       WHERE id=?`,
      [name || '', description || '', cover || '', distance || 0, duration || 0, difficulty || 'easy', suitable_for || '', spotsJson, coverImagesJson, tips || '', sort || 0, status !== undefined ? status : 1, id]
    );
    
    const rows = await query('SELECT * FROM guide_routes WHERE id = ?', [id]);
    if (rows[0].spots && typeof rows[0].spots === 'string') {
      try { rows[0].spots = JSON.parse(rows[0].spots); } catch { rows[0].spots = []; }
    }
    if (rows[0].cover_images && typeof rows[0].cover_images === 'string') {
      try { rows[0].cover_images = JSON.parse(rows[0].cover_images); } catch { rows[0].cover_images = []; }
    }
    
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新导览路线失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/guide/routes/:id - 删除导览路线
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM guide_routes WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除导览路线失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
