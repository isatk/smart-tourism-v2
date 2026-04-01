/**
 * 推荐模块路由
 * /api/recommend/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/recommend/ - 个性化推荐（用户）
router.get('/', async (req, res) => {
  try {
    const { user_id, type, page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    if (!user_id) {
      return res.status(400).json({ code: 400, message: 'user_id不能为空' });
    }
    
    let itemTable = 'attractions';
    let itemFields = 'id, name, location, rating, price, images, latitude, longitude';
    if (type === 'hotels') { itemTable = 'hotels'; itemFields = 'id, name, location, rating, price, images, latitude, longitude, star'; }
    else if (type === 'restaurants') { itemTable = 'restaurants'; itemFields = 'id, name, cuisine, location, rating, price, images, latitude, longitude'; }
    
    // 基于用户偏好的推荐
    const prefs = await query(
      'SELECT pref_type, pref_value, weight FROM user_preferences WHERE user_id = ? ORDER BY weight DESC',
      [user_id]
    );
    
    // 获取推荐日志中的项目
    const logs = await query(
      `SELECT item_id, score, reason FROM recommend_logs 
       WHERE user_id = ? AND type = ? AND clicked = 0
       ORDER BY score DESC, position ASC
       LIMIT ? OFFSET ?`,
      [user_id, type || 'attractions', parseInt(pageSize), offset]
    );
    
    if (logs.length === 0) {
      // 无推荐记录时返回热门项目
      const hotItems = await query(
        `SELECT i.${itemFields} FROM ${itemTable} i 
         WHERE i.status = 'active' 
         ORDER BY i.rating DESC, i.reviews DESC 
         LIMIT ? OFFSET ?`,
        [parseInt(pageSize), offset]
      );
      
      hotItems.forEach(item => {
        if (item.images && typeof item.images === 'string') {
          try { item.images = JSON.parse(item.images); } catch { item.images = []; }
        }
        // 取第一张图片作为cover
        if (Array.isArray(item.images) && item.images.length > 0) {
          item.cover = item.images[0];
        } else {
          item.cover = '';
        }
      });
      
      return res.json({ code: 0, data: { list: hotItems, total: hotItems.length, source: 'hot' } });
    }
    
    // 获取推荐项目详情
    const itemIds = logs.map(l => l.item_id);
    const placeholders = itemIds.map(() => '?').join(',');
    const items = await query(
      `SELECT ${itemFields} FROM ${itemTable} WHERE id IN (${placeholders}) AND status = 'active'`,
      itemIds
    );
    
    // 按推荐分数排序
    const itemMap = {};
    items.forEach(item => { itemMap[item.id] = item; });
    const ordered = logs.map(log => ({ ...itemMap[log.item_id], _score: log.score, _reason: log.reason }));
    
    ordered.forEach(item => {
      if (item.images && typeof item.images === 'string') {
        try { item.images = JSON.parse(item.images); } catch { item.images = []; }
      }
      if (Array.isArray(item.images) && item.images.length > 0) {
        item.cover = item.images[0];
      } else {
        item.cover = '';
      }
    });
    
    res.json({ code: 0, data: { list: ordered, total: ordered.length, source: 'personal' } });
  } catch (error) {
    console.error('获取个性化推荐失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/recommend/hot - 热门推荐
router.get('/hot', async (req, res) => {
  try {
    const { type = 'attractions', page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    let itemTable, fields;
    if (type === 'attractions') {
      itemTable = 'attractions';
      fields = 'id, name, location, rating, price, images, latitude, longitude, reviews, open_time';
    } else if (type === 'hotels') {
      itemTable = 'hotels';
      fields = 'id, name, location, rating, price, images, latitude, longitude, star';
    } else if (type === 'restaurants') {
      itemTable = 'restaurants';
      fields = 'id, name, cuisine, location, rating, price, images, latitude, longitude';
    } else {
      return res.status(400).json({ code: 400, message: '无效的类型' });
    }
    
    const rows = await query(
      `SELECT ${fields} FROM ${itemTable} 
       WHERE status = 'active' 
       ORDER BY rating DESC, reviews DESC 
       LIMIT ? OFFSET ?`,
      [parseInt(pageSize), offset]
    );
    
    rows.forEach(row => {
      if (row.images && typeof row.images === 'string') {
        try { row.images = JSON.parse(row.images); } catch { row.images = []; }
      }
      if (Array.isArray(row.images) && row.images.length > 0) {
        row.cover = row.images[0];
      } else {
        row.cover = '';
      }
    });
    
    const totalResult = await query(`SELECT COUNT(*) as total FROM ${itemTable} WHERE status = 'active'`);
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取热门推荐失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/recommend/similar - 相似推荐
router.get('/similar', async (req, res) => {
  try {
    const { item_id, type = 'attractions', limit = 10 } = req.query;
    
    if (!item_id) {
      return res.status(400).json({ code: 400, message: 'item_id不能为空' });
    }
    
    // 获取目标项目的信息
    let itemTable, itemFields;
    if (type === 'attractions') {
      itemTable = 'attractions'; itemFields = 'id, name, location, rating, price, images, tags, latitude, longitude';
    } else if (type === 'hotels') {
      itemTable = 'hotels'; itemFields = 'id, name, location, rating, price, images, star, latitude, longitude';
    } else if (type === 'restaurants') {
      itemTable = 'restaurants'; itemFields = 'id, name, cuisine, location, rating, price, images, latitude, longitude';
    } else {
      return res.status(400).json({ code: 400, message: '无效的类型' });
    }
    
    const target = await query(`SELECT ${itemFields} FROM ${itemTable} WHERE id = ?`, [item_id]);
    
    if (target.length === 0) {
      return res.status(404).json({ code: 404, message: '项目不存在' });
    }
    
    const targetItem = target[0];
    let targetTags = [];
    if (targetItem.tags) {
      if (typeof targetItem.tags === 'string') {
        try { targetTags = JSON.parse(targetItem.tags); } catch { targetTags = []; }
      } else {
        targetTags = targetItem.tags;
      }
    }
    
    // 基于标签和评分相似度查找
    let rows;
    if (targetTags.length > 0) {
      rows = await query(
        `SELECT ${itemFields}, 
                CASE WHEN tags IS NOT NULL THEN 1 ELSE 0 END as has_tags,
                ABS(rating - ?) as rating_diff
         FROM ${itemTable} 
         WHERE id != ? AND status = 'active' 
         ORDER BY has_tags DESC, rating_diff ASC 
         LIMIT ?`,
        [targetItem.rating, item_id, parseInt(limit)]
      );
    } else {
      rows = await query(
        `SELECT ${itemFields}, ABS(rating - ?) as rating_diff
         FROM ${itemTable} 
         WHERE id != ? AND status = 'active' 
         ORDER BY rating_diff ASC 
         LIMIT ?`,
        [targetItem.rating, item_id, parseInt(limit)]
      );
    }
    
    rows.forEach(row => {
      if (row.images && typeof row.images === 'string') {
        try { row.images = JSON.parse(row.images); } catch { row.images = []; }
      }
      if (row.tags && typeof row.tags === 'string') {
        try { row.tags = JSON.parse(row.tags); } catch { row.tags = []; }
      }
      if (Array.isArray(row.images) && row.images.length > 0) {
        row.cover = row.images[0];
      } else {
        row.cover = '';
      }
    });
    
    if (targetItem.images && typeof targetItem.images === 'string') {
      try { targetItem.images = JSON.parse(targetItem.images); } catch { targetItem.images = []; }
    }
    if (Array.isArray(targetItem.images) && targetItem.images.length > 0) {
      targetItem.cover = targetItem.images[0];
    } else {
      targetItem.cover = '';
    }
    
    res.json({ code: 0, data: { list: rows, target: targetItem } });
  } catch (error) {
    console.error('获取相似推荐失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/recommend/logs - 推荐日志（管理端）
router.get('/logs', authMiddleware, async (req, res) => {
  try {
    const { user_id, type, page = 1, pageSize = 50 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    let where = 'WHERE 1=1';
    const params = [];
    
    if (user_id) { where += ' AND user_id = ?'; params.push(user_id); }
    if (type) { where += ' AND type = ?'; params.push(type); }
    
    const rows = await query(
      `SELECT * FROM recommend_logs ${where} ORDER BY create_time DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    const totalResult = await query(`SELECT COUNT(*) as total FROM recommend_logs ${where}`, params);
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取推荐日志失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/recommend/click - 记录推荐点击
router.post('/click', async (req, res) => {
  try {
    const { user_id, type, item_id } = req.body;
    
    if (!user_id || !type || !item_id) {
      return res.status(400).json({ code: 400, message: '参数不完整' });
    }
    
    await query(
      'UPDATE recommend_logs SET clicked = 1 WHERE user_id = ? AND type = ? AND item_id = ? ORDER BY create_time DESC LIMIT 1',
      [user_id, type, item_id]
    );
    
    res.json({ code: 0, message: '点击已记录' });
  } catch (error) {
    console.error('记录推荐点击失败:', error);
    res.status(500).json({ code: 500, message: '记录失败' });
  }
});

// POST /api/recommend/preference - 设置用户偏好
router.post('/preference', async (req, res) => {
  try {
    const { user_id, pref_type, pref_value, weight } = req.body;
    
    if (!user_id || !pref_type || !pref_value) {
      return res.status(400).json({ code: 400, message: '参数不完整' });
    }
    
    await query(
      `INSERT INTO user_preferences (user_id, pref_type, pref_value, weight, update_time) 
       VALUES (?, ?, ?, ?, NOW())
       ON DUPLICATE KEY UPDATE weight=VALUES(weight), update_time=NOW()`,
      [user_id, pref_type, pref_value, weight || 1.0]
    );
    
    res.json({ code: 0, message: '偏好已保存' });
  } catch (error) {
    console.error('保存用户偏好失败:', error);
    res.status(500).json({ code: 500, message: '保存失败' });
  }
});

module.exports = router;
