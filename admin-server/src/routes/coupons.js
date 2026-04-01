const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const { query } = require('../db/database');

const router = express.Router();
router.use(authMiddleware);

router.get('/', async (req, res) => {
  try {
    const { page = 1, pageSize = 10, status = '' } = req.query;
    
    let whereClause = '1=1';
    const params = [];
    
    if (status) {
      whereClause += ' AND status = ?';
      params.push(status);
    }
    
    const countResult = await query(`SELECT COUNT(*) as total FROM coupons WHERE ${whereClause}`, params);
    const total = countResult[0].total;
    
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    const list = await query(
      `SELECT * FROM coupons WHERE ${whereClause} ORDER BY id DESC LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    res.json({ code: 0, data: { list, total } });
  } catch (error) {
    console.error('查询优惠券失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM coupons WHERE id = ?', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '优惠券不存在' });
    }
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});

router.post('/', async (req, res) => {
  try {
    const { name, type, amount, min_amount, valid_days, total_count, status } = req.body;
    
    const result = await query(
      `INSERT INTO coupons (name, type, amount, min_amount, valid_days, total_count, remain_count, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [name, type, amount, min_amount || 0, valid_days, total_count, total_count, status || 1]
    );
    
    const rows = await query('SELECT * FROM coupons WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('添加优惠券失败:', error);
    res.status(500).json({ code: 500, message: '添加失败' });
  }
});

router.put('/:id', async (req, res) => {
  try {
    const { name, type, amount, min_amount, valid_days, total_count, status } = req.body;
    
    await query(
      `UPDATE coupons SET name=?, type=?, amount=?, min_amount=?, valid_days=?, total_count=?, status=? WHERE id=?`,
      [name, type, amount, min_amount || 0, valid_days, total_count, status, req.params.id]
    );
    
    const rows = await query('SELECT * FROM coupons WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    await query('DELETE FROM coupons WHERE id = ?', [req.params.id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
