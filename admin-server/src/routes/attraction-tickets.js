const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();
router.use(authMiddleware);

// GET /api/attraction-tickets?attraction_id=xxx  获取某景点的票种列表
router.get('/', async (req, res) => {
  try {
    const { attraction_id, page = 1, pageSize = 10 } = req.query;

    let whereClause = '1=1';
    const params = [];

    if (attraction_id) {
      whereClause += ' AND attraction_id = ?';
      params.push(parseInt(attraction_id));
    }

    const countResult = await query(`SELECT COUNT(*) as total FROM attraction_tickets WHERE ${whereClause}`, params);
    const total = countResult[0].total;

    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const list = await query(
      `SELECT * FROM attraction_tickets WHERE ${whereClause} ORDER BY id DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );

    // 查询景点名称
    if (list.length > 0) {
      const attractionIds = [...new Set(list.map(t => t.attraction_id))];
      const attractions = await query(`SELECT id, name FROM attractions WHERE id IN (${attractionIds.map(() => '?').join(',')})`, attractionIds);
      const attractionMap = {};
      attractions.forEach(a => { attractionMap[a.id] = a.name; });
      list.forEach(t => {
        t.attractionName = attractionMap[t.attraction_id] || '';
      });
    }

    res.json({ code: 0, data: { list, total } });
  } catch (error) {
    console.error('查询票种失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

// GET /api/attraction-tickets/:id
router.get('/:id', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM attraction_tickets WHERE id = ?', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '票种不存在' });
    }
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

// POST /api/attraction-tickets 新增票种
router.post('/', async (req, res) => {
  try {
    const { attraction_id, name, price, original_price, stock, valid_days, description, status } = req.body;

    const result = await query(
      `INSERT INTO attraction_tickets (attraction_id, name, price, original_price, stock, valid_days, description, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [parseInt(attraction_id) || 0, name || '', parseFloat(price) || 0, parseFloat(original_price) || 0, parseInt(stock) || 0, parseInt(valid_days) || 1, description || '', status !== undefined ? status : 1]
    );

    const rows = await query('SELECT * FROM attraction_tickets WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('添加票种失败:', error);
    res.status(500).json({ code: 500, message: '添加失败' });
  }
});

// PUT /api/attraction-tickets/:id 更新票种
router.put('/:id', async (req, res) => {
  try {
    const { attraction_id, name, price, original_price, stock, valid_days, description, status } = req.body;

    await query(
      `UPDATE attraction_tickets SET attraction_id=?, name=?, price=?, original_price=?, stock=?, valid_days=?, description=?, status=? WHERE id=?`,
      [parseInt(attraction_id) || 0, name || '', parseFloat(price) || 0, parseFloat(original_price) || 0, parseInt(stock) || 0, parseInt(valid_days) || 1, description || '', status !== undefined ? status : 1, req.params.id]
    );

    const rows = await query('SELECT * FROM attraction_tickets WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新票种失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/attraction-tickets/:id 删除票种
router.delete('/:id', async (req, res) => {
  try {
    await query('DELETE FROM attraction_tickets WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
