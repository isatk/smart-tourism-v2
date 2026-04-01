const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

router.get('/', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM banners WHERE status = 1 ORDER BY sort ASC, id DESC');
    res.json({ code: 0, data: { list: rows, total: rows.length } });
  } catch (error) {
    console.error('获取轮播图失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

router.get('/list', async (req, res) => {
  try {
    const { page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    const rows = await query(`SELECT * FROM banners ORDER BY sort ASC, id DESC LIMIT ? OFFSET ?`, [parseInt(pageSize), offset]);
    const totalResult = await query('SELECT COUNT(*) as total FROM banners');
    const total = totalResult[0].total;
    
    res.json({ code: 0, data: { list: rows, total } });
  } catch (error) {
    console.error('获取轮播图列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

router.post('/', authMiddleware, async (req, res) => {
  try {
    const { title, image, link_type, link_value, sort, status } = req.body;
    
    if (!title || !image) {
      return res.status(400).json({ code: 400, message: '标题和图片不能为空' });
    }
    
    await query(
      'INSERT INTO banners (title, image, link_type, link_value, sort, status, create_time, update_time) VALUES (?, ?, ?, ?, ?, ?, NOW(), NOW())',
      [title, image, link_type || '', link_value || '', sort || 0, status !== undefined ? status : 1]
    );
    
    const rows = await query('SELECT * FROM banners ORDER BY id DESC LIMIT 1');
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('添加轮播图失败:', error);
    res.status(500).json({ code: 500, message: '添加失败' });
  }
});

router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { title, image, link_type, link_value, sort, status } = req.body;
    
    await query(
      'UPDATE banners SET title=?, image=?, link_type=?, link_value=?, sort=?, status=?, update_time=NOW() WHERE id=?',
      [title || '', image || '', link_type || '', link_value || '', sort || 0, status !== undefined ? status : 1, id]
    );
    
    const rows = await query('SELECT * FROM banners WHERE id = ?', [id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新轮播图失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM banners WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除轮播图失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
