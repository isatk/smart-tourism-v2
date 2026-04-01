/**
 * 景点知识库路由
 * /api/knowledge/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/knowledge/ - 知识库列表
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
      where += ' AND (title LIKE ? OR content LIKE ?)';
      params.push(`%${keyword}%`, `%${keyword}%`);
    }
    
    const rows = await query(
      `SELECT id, title, category, cover, tags, views, sort, create_time 
       FROM knowledge_base ${where} 
       ORDER BY sort ASC, id DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    // 解析tags JSON
    rows.forEach(r => {
      if (r.tags && typeof r.tags === 'string') {
        try { r.tags = JSON.parse(r.tags); } catch { r.tags = []; }
      }
    });
    
    const totalResult = await query(
      `SELECT COUNT(*) as total FROM knowledge_base ${where}`,
      params
    );
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取知识库列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/knowledge/:id - 知识库详情
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const rows = await query('SELECT * FROM knowledge_base WHERE id = ?', [id]);
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '内容不存在' });
    }
    
    // 增加浏览次数
    await query('UPDATE knowledge_base SET views = views + 1 WHERE id = ?', [id]);
    rows[0].views += 1;
    
    // 解析tags
    if (rows[0].tags && typeof rows[0].tags === 'string') {
      try { rows[0].tags = JSON.parse(rows[0].tags); } catch { rows[0].tags = []; }
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取知识库详情失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/knowledge/ - 创建知识库条目
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { title, category, content, cover, tags, sort, status } = req.body;
    
    if (!title) {
      return res.status(400).json({ code: 400, message: '标题不能为空' });
    }
    
    const tagsJson = tags ? JSON.stringify(tags) : null;
    
    const result = await query(
      `INSERT INTO knowledge_base (title, category, content, cover, tags, sort, status, create_time, update_time) 
       VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), NOW())`,
      [title, category || 'general', content || '', cover || '', tagsJson, sort || 0, status !== undefined ? status : 1]
    );
    
    const rows = await query('SELECT * FROM knowledge_base WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('创建知识库条目失败:', error);
    res.status(500).json({ code: 500, message: '创建失败' });
  }
});

// PUT /api/knowledge/:id - 更新知识库条目
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { title, category, content, cover, tags, sort, status } = req.body;
    
    const tagsJson = tags ? JSON.stringify(tags) : null;
    
    await query(
      `UPDATE knowledge_base 
       SET title=?, category=?, content=?, cover=?, tags=?, sort=?, status=?, update_time=NOW() 
       WHERE id=?`,
      [title || '', category || 'general', content || '', cover || '', tagsJson, sort || 0, status !== undefined ? status : 1, id]
    );
    
    const rows = await query('SELECT * FROM knowledge_base WHERE id = ?', [id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新知识库条目失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/knowledge/:id - 删除知识库条目
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM knowledge_base WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除知识库条目失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
