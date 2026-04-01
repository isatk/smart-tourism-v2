/**
 * 用户指南路由
 * /api/guide/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/guide/ - 用户指南列表
router.get('/', async (req, res) => {
  try {
    const { category, page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    let where = 'WHERE status = 1';
    const params = [];
    
    if (category) {
      where += ' AND category = ?';
      params.push(category);
    }
    
    const rows = await query(
      `SELECT id, title, subtitle, cover, category, icon, sort, create_time 
       FROM user_guides ${where} 
       ORDER BY sort ASC, id DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    const totalResult = await query(
      `SELECT COUNT(*) as total FROM user_guides ${where}`,
      params
    );
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取用户指南列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/guide/categories - 获取指南分类
router.get('/categories', async (req, res) => {
  try {
    const rows = await query(
      'SELECT DISTINCT category, COUNT(*) as count FROM user_guides WHERE status = 1 GROUP BY category'
    );
    res.json({ code: 0, data: rows });
  } catch (error) {
    console.error('获取指南分类失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/guide/:id - 用户指南详情
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const rows = await query('SELECT * FROM user_guides WHERE id = ?', [id]);
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '指南不存在' });
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取用户指南详情失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/guide/ - 创建用户指南
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { title, subtitle, content, cover, category, icon, sort, status } = req.body;
    
    if (!title) {
      return res.status(400).json({ code: 400, message: '标题不能为空' });
    }
    
    const result = await query(
      `INSERT INTO user_guides (title, subtitle, content, cover, category, icon, sort, status, create_time, update_time) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())`,
      [title, subtitle || '', content || '', cover || '', category || 'guide', icon || '', sort || 0, status !== undefined ? status : 1]
    );
    
    const rows = await query('SELECT * FROM user_guides WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('创建用户指南失败:', error);
    res.status(500).json({ code: 500, message: '创建失败' });
  }
});

// PUT /api/guide/:id - 更新用户指南
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { title, subtitle, content, cover, category, icon, sort, status } = req.body;
    
    await query(
      `UPDATE user_guides 
       SET title=?, subtitle=?, content=?, cover=?, category=?, icon=?, sort=?, status=?, update_time=NOW() 
       WHERE id=?`,
      [title || '', subtitle || '', content || '', cover || '', category || 'guide', icon || '', sort || 0, status !== undefined ? status : 1, id]
    );
    
    const rows = await query('SELECT * FROM user_guides WHERE id = ?', [id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新用户指南失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/guide/:id - 删除用户指南
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM user_guides WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除用户指南失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
