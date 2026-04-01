/**
 * 常见问题FAQ路由
 * /api/faq/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/faq/ - FAQ列表
router.get('/', async (req, res) => {
  try {
    const { category, page = 1, pageSize = 20, keyword } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    let where = 'WHERE status = 1';
    const params = [];
    
    if (category) {
      where += ' AND category = ?';
      params.push(category);
    }
    
    if (keyword) {
      where += ' AND (question LIKE ? OR answer LIKE ?)';
      params.push(`%${keyword}%`, `%${keyword}%`);
    }
    
    const rows = await query(
      `SELECT id, question, answer, category, views, sort, create_time 
       FROM faq ${where} 
       ORDER BY sort ASC, id DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    const totalResult = await query(
      `SELECT COUNT(*) as total FROM faq ${where}`,
      params
    );
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取FAQ列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/faq/categories - 获取FAQ分类
router.get('/categories', async (req, res) => {
  try {
    const rows = await query(
      'SELECT DISTINCT category, COUNT(*) as count FROM faq WHERE status = 1 GROUP BY category'
    );
    res.json({ code: 0, data: rows });
  } catch (error) {
    console.error('获取FAQ分类失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/faq/:id - FAQ详情
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const rows = await query('SELECT * FROM faq WHERE id = ?', [id]);
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: 'FAQ不存在' });
    }
    
    await query('UPDATE faq SET views = views + 1 WHERE id = ?', [id]);
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取FAQ详情失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/faq/ - 创建FAQ
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { question, answer, category, sort, status } = req.body;
    
    if (!question || !answer) {
      return res.status(400).json({ code: 400, message: '问题和回答不能为空' });
    }
    
    const result = await query(
      `INSERT INTO faq (question, answer, category, sort, status, create_time, update_time) 
       VALUES (?, ?, ?, ?, ?, NOW(), NOW())`,
      [question, answer, category || 'general', sort || 0, status !== undefined ? status : 1]
    );
    
    const rows = await query('SELECT * FROM faq WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('创建FAQ失败:', error);
    res.status(500).json({ code: 500, message: '创建失败' });
  }
});

// PUT /api/faq/:id - 更新FAQ
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { question, answer, category, sort, status } = req.body;
    
    await query(
      `UPDATE faq 
       SET question=?, answer=?, category=?, sort=?, status=?, update_time=NOW() 
       WHERE id=?`,
      [question || '', answer || '', category || 'general', sort || 0, status !== undefined ? status : 1, id]
    );
    
    const rows = await query('SELECT * FROM faq WHERE id = ?', [id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新FAQ失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/faq/:id - 删除FAQ
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM faq WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除FAQ失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
