const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();
router.use(authMiddleware);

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
    
    const countResult = await query(`SELECT COUNT(*) as total FROM attractions WHERE ${whereClause}`, params);
    const total = countResult[0].total;
    
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const list = await query(
      `SELECT * FROM attractions WHERE ${whereClause} ORDER BY sort DESC, id DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    list.forEach(item => {
      if (item.tags && typeof item.tags === 'string') {
        try { item.tags = JSON.parse(item.tags); } catch (e) { item.tags = []; }
      }
      if (item.images && typeof item.images === 'string') {
        try { item.images = JSON.parse(item.images); } catch (e) { item.images = []; }
      }
      if (item.facilities && typeof item.facilities === 'string') {
        try { item.facilities = JSON.parse(item.facilities); } catch (e) { item.facilities = []; }
      }
    });
    
    res.json({ code: 0, data: { list, total } });
  } catch (error) {
    console.error('查询景点失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM attractions WHERE id = ?', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '景点不存在' });
    }
    
    const item = rows[0];
    if (item.tags && typeof item.tags === 'string') {
      try { item.tags = JSON.parse(item.tags); } catch (e) { item.tags = []; }
    }
    if (item.images && typeof item.images === 'string') {
      try { item.images = JSON.parse(item.images); } catch (e) { item.images = []; }
    }
    if (item.facilities && typeof item.facilities === 'string') {
      try { item.facilities = JSON.parse(item.facilities); } catch (e) { item.facilities = []; }
    }
    
    res.json({ code: 0, data: item });
  } catch (error) {
    console.error('查询景点详情失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.post('/', async (req, res) => {
  try {
    const { name, location, latitude, longitude, price, open_time, description, tags, cover, images, facilities, notice, status, sort } = req.body;
    
    const tagsJson = Array.isArray(tags) ? JSON.stringify(tags) : (tags || '[]');
    const imagesJson = Array.isArray(images) ? JSON.stringify(images) : (images || '[]');
    const facilitiesJson = Array.isArray(facilities) ? JSON.stringify(facilities) : (facilities || '[]');
    
    const result = await query(
      `INSERT INTO attractions (name, location, latitude, longitude, price, open_time, description, tags, cover, images, facilities, notice, status, sort) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [name, location, parseFloat(latitude) || null, parseFloat(longitude) || null, parseFloat(price) || 0, open_time, description, tagsJson, cover || '', imagesJson, facilitiesJson, notice, status || 'active', sort || 0]
    );
    
    const rows = await query('SELECT * FROM attractions WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('添加景点失败:', error);
    res.status(500).json({ code: 500, message: '添加失败: ' + error.message });
  }
});

router.put('/:id', async (req, res) => {
  try {
    const { name, location, latitude, longitude, price, open_time, description, tags, cover, images, facilities, notice, status, sort } = req.body;
    
    const tagsJson = Array.isArray(tags) ? JSON.stringify(tags) : (tags || '[]');
    const imagesJson = Array.isArray(images) ? JSON.stringify(images) : (images || '[]');
    const facilitiesJson = Array.isArray(facilities) ? JSON.stringify(facilities) : (facilities || '[]');
    
    const lat = latitude !== undefined && latitude !== null && latitude !== '' ? parseFloat(latitude) : null;
    const lng = longitude !== undefined && longitude !== null && longitude !== '' ? parseFloat(longitude) : null;
    const p = price !== undefined && price !== null && price !== '' ? parseFloat(price) : 0;
    
    await query(
      `UPDATE attractions SET name=?, location=?, latitude=?, longitude=?, price=?, open_time=?, description=?, tags=?, cover=?, images=?, facilities=?, notice=?, status=?, sort=? WHERE id=?`,
      [name || '', location || '', lat, lng, p, open_time || '', description || '', tagsJson, cover || '', imagesJson, facilitiesJson, notice || '', status || 'active', sort || 0, req.params.id]
    );
    
    const rows = await query('SELECT * FROM attractions WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新景点失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    await query('DELETE FROM attractions WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除景点失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
