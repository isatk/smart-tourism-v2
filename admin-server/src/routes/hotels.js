const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();
router.use(authMiddleware);

function parseJsonFields(item) {
  ['tags', 'images', 'facilities', 'services'].forEach(field => {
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
      whereClause += ' AND (name LIKE ? OR location LIKE ?)';
      params.push(`%${keyword}%`, `%${keyword}%`);
    }
    if (status) {
      whereClause += ' AND status = ?';
      params.push(status);
    }
    
    const countResult = await query(`SELECT COUNT(*) as total FROM hotels WHERE ${whereClause}`, params);
    const total = countResult[0].total;
    
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const list = await query(
      `SELECT * FROM hotels WHERE ${whereClause} ORDER BY sort DESC, id DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    res.json({ code: 0, data: { list: list.map(parseJsonFields), total } });
  } catch (error) {
    console.error('查询酒店失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM hotels WHERE id = ?', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '酒店不存在' });
    }
    res.json({ code: 0, data: parseJsonFields(rows[0]) });
  } catch (error) {
    console.error('查询酒店详情失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.post('/', async (req, res) => {
  try {
    const { name, location, latitude, longitude, star, price, description, tags, facilities, services, cover, images, status, sort } = req.body;
    
    const lat = latitude !== undefined && latitude !== null && latitude !== '' ? parseFloat(latitude) : null;
    const lng = longitude !== undefined && longitude !== null && longitude !== '' ? parseFloat(longitude) : null;
    const p = price !== undefined && price !== null && price !== '' ? parseFloat(price) : 0;
    
    const result = await query(
      `INSERT INTO hotels (name, location, latitude, longitude, star, price, description, tags, facilities, services, cover, images, status, sort) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [name || '', location || '', lat, lng, star || 3, p, description || '', JSON.stringify(tags || []), JSON.stringify(facilities || []), JSON.stringify(services || []), cover || '', JSON.stringify(images || []), status || 'active', sort || 0]
    );
    
    const rows = await query('SELECT * FROM hotels WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: parseJsonFields(rows[0]) });
  } catch (error) {
    console.error('添加酒店失败:', error);
    res.status(500).json({ code: 500, message: '添加失败' });
  }
});

router.put('/:id', async (req, res) => {
  try {
    const { name, location, latitude, longitude, star, price, description, tags, facilities, services, cover, images, status, sort } = req.body;
    
    const lat = latitude !== undefined && latitude !== null && latitude !== '' ? parseFloat(latitude) : null;
    const lng = longitude !== undefined && longitude !== null && longitude !== '' ? parseFloat(longitude) : null;
    const p = price !== undefined && price !== null && price !== '' ? parseFloat(price) : 0;
    
    await query(
      `UPDATE hotels SET name=?, location=?, latitude=?, longitude=?, star=?, price=?, description=?, tags=?, facilities=?, services=?, cover=?, images=?, status=?, sort=? WHERE id=?`,
      [name || '', location || '', lat, lng, star || 3, p, description || '', JSON.stringify(tags || []), JSON.stringify(facilities || []), JSON.stringify(services || []), cover || '', JSON.stringify(images || []), status || 'active', sort || 0, req.params.id]
    );
    
    const rows = await query('SELECT * FROM hotels WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '更新成功', data: parseJsonFields(rows[0]) });
  } catch (error) {
    console.error('更新酒店失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    await query('DELETE FROM hotels WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除酒店失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
