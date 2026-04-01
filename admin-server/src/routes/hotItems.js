const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();
router.use(authMiddleware);

router.get('/', async (req, res) => {
  try {
    const { type = 'attractions', page = 1, pageSize = 20 } = req.query;
    
    const tableMap = {
      attractions: 'hot_attractions',
      hotels: 'hot_hotels',
      restaurants: 'hot_restaurants'
    };
    
    const itemTableMap = {
      attractions: 'attractions',
      hotels: 'hotels',
      restaurants: 'restaurants'
    };
    
    const selectFields = {
      attractions: 'i.name, i.location, i.rating, i.price, i.images, i.cover, i.latitude, i.longitude, i.reviews, i.open_time',
      hotels: 'i.name, i.location, i.rating, i.price, i.images, i.cover, i.star, i.latitude, i.longitude',
      restaurants: 'i.name, i.cuisine, i.location, i.rating, i.price, i.images, i.cover, i.latitude, i.longitude'
    };
    
    const table = tableMap[type];
    const itemTable = itemTableMap[type];
    const fields = selectFields[type];
    
    if (!table) {
      return res.status(400).json({ code: 400, message: '无效的类型' });
    }
    
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    const rows = await query(
      `SELECT h.item_id, h.sort, ${fields}
       FROM ${table} h
       JOIN ${itemTable} i ON h.item_id = i.id
       ORDER BY h.sort ASC, h.id ASC
       LIMIT ? OFFSET ?`,
      [parseInt(pageSize), offset]
    );
    
    const countResult = await query(`SELECT COUNT(*) as total FROM ${table}`);
    
    rows.forEach(row => {
      if (row.images && typeof row.images === 'string') {
        try { row.images = JSON.parse(row.images); } catch (e) { row.images = []; }
      }
    });
    
    res.json({ code: 0, data: { list: rows, total: countResult[0].total } });
  } catch (error) {
    console.error('获取热门推荐失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

router.post('/', async (req, res) => {
  try {
    const { type, item_id, sort } = req.body;
    
    const tableMap = {
      attractions: 'hot_attractions',
      hotels: 'hot_hotels',
      restaurants: 'hot_restaurants'
    };
    
    const itemTableMap = {
      attractions: 'attractions',
      hotels: 'hotels',
      restaurants: 'restaurants'
    };
    
    const table = tableMap[type];
    const itemTable = itemTableMap[type];
    
    if (!table) {
      return res.status(400).json({ code: 400, message: '无效的类型' });
    }
    
    const existing = await query(
      `SELECT id FROM ${table} WHERE item_id = ?`,
      [item_id]
    );
    
    if (existing.length > 0) {
      return res.status(400).json({ code: 400, message: '该项目已在热门推荐中' });
    }
    
    const maxSort = await query(
      `SELECT MAX(sort) as max_sort FROM ${table}`
    );
    
    const newSort = sort || ((maxSort[0].max_sort || 0) + 1);
    
    await query(
      `INSERT INTO ${table} (item_id, sort, create_time) VALUES (?, ?, NOW())`,
      [item_id, newSort]
    );
    
    res.json({ code: 0, message: '添加成功' });
  } catch (error) {
    console.error('添加热门推荐失败:', error);
    res.status(500).json({ code: 500, message: '添加失败' });
  }
});

router.delete('/', async (req, res) => {
  try {
    const type = req.query.type || req.body.type;
    const item_id = req.query.item_id || req.body.item_id;
    
    const tableMap = {
      attractions: 'hot_attractions',
      hotels: 'hot_hotels',
      restaurants: 'hot_restaurants'
    };
    
    const table = tableMap[type];
    
    if (!table) {
      return res.status(400).json({ code: 400, message: '无效的类型' });
    }
    
    await query(`DELETE FROM ${table} WHERE item_id = ?`, [item_id]);
    
    res.json({ code: 0, message: '移除成功' });
  } catch (error) {
    console.error('移除热门推荐失败:', error);
    res.status(500).json({ code: 500, message: '移除失败' });
  }
});

router.put('/swap', async (req, res) => {
  try {
    const { type, id1, sort1, id2, sort2 } = req.body;
    
    const tableMap = {
      attractions: 'hot_attractions',
      hotels: 'hot_hotels',
      restaurants: 'hot_restaurants'
    };
    
    const table = tableMap[type];
    
    if (!table) {
      return res.status(400).json({ code: 400, message: '无效的类型' });
    }
    
    await query(
      `UPDATE ${table} SET sort = ? WHERE item_id = ?`,
      [sort1, id2]
    );
    await query(
      `UPDATE ${table} SET sort = ? WHERE item_id = ?`,
      [sort2, id1]
    );
    
    res.json({ code: 0, message: '排序更新成功' });
  } catch (error) {
    console.error('更新排序失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

module.exports = router;
