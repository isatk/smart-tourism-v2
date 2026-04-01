/**
 * 位置服务路由
 * /api/location/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/location/nearby - 附近位置查询
router.get('/nearby', async (req, res) => {
  try {
    const { latitude, longitude, radius = 1000, type, limit = 20 } = req.query;
    
    if (!latitude || !longitude) {
      return res.status(400).json({ code: 400, message: '经纬度不能为空' });
    }
    
    // Haversine公式计算距离，支持任意类型
    const lat = parseFloat(latitude);
    const lng = parseFloat(longitude);
    const rad = parseFloat(radius);
    const lim = parseInt(limit);
    
    let where = 'WHERE indoor = 0';
    const params = [];
    
    if (type) {
      where += ' AND type = ?';
      params.push(type);
    }
    
    // 使用MySQL空间查询简化版（基于矩形范围预过滤，再用PHP/Python计算距离）
    const latDelta = rad / 111000; // 约111km/度
    const lngDelta = rad / (111000 * Math.cos(lat * Math.PI / 180));
    
    where += ' AND latitude BETWEEN ? AND ? AND longitude BETWEEN ? AND ?';
    params.push(lat - latDelta, lat + latDelta, lng - lngDelta, lng + lngDelta);
    
    const rows = await query(
      `SELECT id, type, item_id, name, latitude, longitude, address, building, poi_type,
              (6371 * acos(cos(radians(?)) * cos(radians(latitude)) * cos(radians(longitude) - radians(?)) + sin(radians(?)) * sin(radians(latitude)))) AS distance
       FROM location_cache ${where}
       HAVING distance <= ?
       ORDER BY distance ASC
       LIMIT ?`,
      [lat, lng, lat, rad, lim]
    );
    
    res.json({ code: 0, data: { list: rows, count: rows.length } });
  } catch (error) {
    console.error('附近位置查询失败:', error);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

// GET /api/location/indoor - 室内导览位置
router.get('/indoor', async (req, res) => {
  try {
    const { building } = req.query;
    
    let where = 'WHERE indoor = 1';
    const params = [];
    
    if (building) {
      where += ' AND building = ?';
      params.push(building);
    }
    
    const rows = await query(
      `SELECT id, type, item_id, name, latitude, longitude, address, floor, building, poi_type 
       FROM location_cache ${where} 
       ORDER BY building ASC, floor ASC, name ASC`,
      params
    );
    
    res.json({ code: 0, data: { list: rows, count: rows.length } });
  } catch (error) {
    console.error('室内位置查询失败:', error);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

// GET /api/location/item/:type/:id - 获取项目位置
router.get('/item/:type/:id', async (req, res) => {
  try {
    const { type, id } = req.params;
    
    const rows = await query(
      'SELECT * FROM location_cache WHERE type = ? AND item_id = ?',
      [type, id]
    );
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '位置信息不存在' });
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取项目位置失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/location/ - 添加位置数据
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { type, item_id, name, latitude, longitude, address, floor, building, indoor, poi_type } = req.body;
    
    if (!type || !item_id || !latitude || !longitude) {
      return res.status(400).json({ code: 400, message: '类型、项目ID、纬度、经度不能为空' });
    }
    
    // 使用REPLACE INTO实现upsert
    await query(
      `INSERT INTO location_cache (type, item_id, name, latitude, longitude, address, floor, building, indoor, poi_type, update_time) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())
       ON DUPLICATE KEY UPDATE name=VALUES(name), latitude=VALUES(latitude), longitude=VALUES(longitude), address=VALUES(address), floor=VALUES(floor), building=VALUES(building), indoor=VALUES(indoor), poi_type=VALUES(poi_type), update_time=NOW()`,
      [type, item_id, name || '', latitude, longitude, address || '', floor || '', building || '', indoor || 0, poi_type || '']
    );
    
    const rows = await query('SELECT * FROM location_cache WHERE type = ? AND item_id = ?', [type, item_id]);
    res.json({ code: 0, message: '保存成功', data: rows[0] });
  } catch (error) {
    console.error('添加位置数据失败:', error);
    res.status(500).json({ code: 500, message: '保存失败' });
  }
});

// PUT /api/location/:id - 更新位置数据
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { name, latitude, longitude, address, floor, building, indoor, poi_type } = req.body;
    
    await query(
      `UPDATE location_cache 
       SET name=?, latitude=?, longitude=?, address=?, floor=?, building=?, indoor=?, poi_type=?, update_time=NOW() 
       WHERE id=?`,
      [name || '', latitude || 0, longitude || 0, address || '', floor || '', building || '', indoor || 0, poi_type || '', id]
    );
    
    const rows = await query('SELECT * FROM location_cache WHERE id = ?', [id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新位置数据失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/location/:id - 删除位置数据
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM location_cache WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除位置数据失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

// POST /api/location/user - 记录用户位置
router.post('/user', async (req, res) => {
  try {
    const { user_id, latitude, longitude, accuracy, floor } = req.body;
    
    if (!latitude || !longitude) {
      return res.status(400).json({ code: 400, message: '经纬度不能为空' });
    }
    
    const result = await query(
      `INSERT INTO user_locations (user_id, latitude, longitude, accuracy, floor, create_time) 
       VALUES (?, ?, ?, ?, ?, NOW())`,
      [user_id || null, latitude, longitude, accuracy || 0, floor || '']
    );
    
    res.json({ code: 0, message: '位置已记录', data: { id: result.insertId } });
  } catch (error) {
    console.error('记录用户位置失败:', error);
    res.status(500).json({ code: 500, message: '记录失败' });
  }
});

// GET /api/location/user/:userId - 获取用户最新位置
router.get('/user/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    
    const rows = await query(
      'SELECT * FROM user_locations WHERE user_id = ? ORDER BY create_time DESC LIMIT 1',
      [userId]
    );
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '无位置记录' });
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取用户位置失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

module.exports = router;
