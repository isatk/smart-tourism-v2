const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();
router.use(authMiddleware);

function parseJsonFields(item) {
  ['tags', 'images', 'features'].forEach(field => {
    if (item[field] && typeof item[field] === 'string') {
      try { item[field] = JSON.parse(item[field]); } catch (e) { item[field] = []; }
    }
  });
  return item;
}

router.get('/', async (req, res) => {
  try {
    const { page = 1, pageSize = 10, keyword = '', status = '' } = req.query;
    
    let whereClause = '1=1';
    const params = [];
    
    if (keyword) {
      whereClause += ' AND (name LIKE ? OR cuisine LIKE ?)';
      params.push(`%${keyword}%`, `%${keyword}%`);
    }
    if (status) {
      whereClause += ' AND status = ?';
      params.push(status);
    }
    
    const countResult = await query(`SELECT COUNT(*) as total FROM restaurants WHERE ${whereClause}`, params);
    const total = countResult[0].total;
    
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const list = await query(
      `SELECT * FROM restaurants WHERE ${whereClause} ORDER BY sort DESC, id DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    res.json({ code: 0, data: { list: list.map(parseJsonFields), total } });
  } catch (error) {
    console.error('查询餐厅失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM restaurants WHERE id = ?', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '餐厅不存在' });
    }
    res.json({ code: 0, data: parseJsonFields(rows[0]) });
  } catch (error) {
    console.error('查询餐厅详情失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.post('/', async (req, res) => {
  try {
    const { name, cuisine, location, latitude, longitude, price, open_time, description, tags, cover, features, images, status, sort } = req.body;
    
    const lat = latitude !== undefined && latitude !== null && latitude !== '' ? parseFloat(latitude) : null;
    const lng = longitude !== undefined && longitude !== null && longitude !== '' ? parseFloat(longitude) : null;
    const p = price !== undefined && price !== null && price !== '' ? parseFloat(price) : 0;
    
    const result = await query(
      `INSERT INTO restaurants (name, cuisine, location, latitude, longitude, price, open_time, description, tags, cover, features, images, status, sort) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [name || '', cuisine || '', location || '', lat, lng, p, open_time || '', description || '', JSON.stringify(tags || []), cover || '', JSON.stringify(features || []), JSON.stringify(images || []), status || 'active', sort || 0]
    );
    
    const rows = await query('SELECT * FROM restaurants WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: parseJsonFields(rows[0]) });
  } catch (error) {
    console.error('添加餐厅失败:', error);
    res.status(500).json({ code: 500, message: '添加失败' });
  }
});

router.put('/:id', async (req, res) => {
  try {
    const { name, cuisine, location, latitude, longitude, price, open_time, description, tags, cover, features, images, status, sort } = req.body;
    
    const lat = latitude !== undefined && latitude !== null && latitude !== '' ? parseFloat(latitude) : null;
    const lng = longitude !== undefined && longitude !== null && longitude !== '' ? parseFloat(longitude) : null;
    const p = price !== undefined && price !== null && price !== '' ? parseFloat(price) : 0;
    
    await query(
      `UPDATE restaurants SET name=?, cuisine=?, location=?, latitude=?, longitude=?, price=?, open_time=?, description=?, tags=?, cover=?, features=?, images=?, status=?, sort=? WHERE id=?`,
      [name || '', cuisine || '', location || '', lat, lng, p, open_time || '', description || '', JSON.stringify(tags || []), cover || '', JSON.stringify(features || []), JSON.stringify(images || []), status || 'active', sort || 0, req.params.id]
    );
    
    const rows = await query('SELECT * FROM restaurants WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '更新成功', data: parseJsonFields(rows[0]) });
  } catch (error) {
    console.error('更新餐厅失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    await query('DELETE FROM restaurants WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除餐厅失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
