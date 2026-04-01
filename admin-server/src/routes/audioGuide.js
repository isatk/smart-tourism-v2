/**
 * 语音导览路由
 * /api/audio-guide/*
 */
const express = require('express');
const { query } = require('../db/database');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// GET /api/audio-guide/ - 语音导览列表
router.get('/', async (req, res) => {
  try {
    const { spot_id, page = 1, pageSize = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(pageSize);
    
    let where = 'WHERE status = 1';
    const params = [];
    
    if (spot_id) {
      where += ' AND spot_id = ?';
      params.push(spot_id);
    }
    
    const rows = await query(
      `SELECT id, spot_id, spot_name, title, description, audio_url, duration, cover, sort, create_time 
       FROM audio_guides ${where} 
       ORDER BY sort ASC, id DESC 
       LIMIT ? OFFSET ?`,
      [...params, parseInt(pageSize), offset]
    );
    
    const totalResult = await query(
      `SELECT COUNT(*) as total FROM audio_guides ${where}`,
      params
    );
    
    res.json({ code: 0, data: { list: rows, total: totalResult[0].total } });
  } catch (error) {
    console.error('获取语音导览列表失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// GET /api/audio-guide/:id - 语音导览详情
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const rows = await query('SELECT * FROM audio_guides WHERE id = ?', [id]);
    
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '语音导览不存在' });
    }
    
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('获取语音导览详情失败:', error);
    res.status(500).json({ code: 500, message: '获取失败' });
  }
});

// POST /api/audio-guide/ - 创建语音导览
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { spot_id, spot_name, title, description, audio_url, duration, script, cover, sort, status } = req.body;
    
    if (!title || !audio_url) {
      return res.status(400).json({ code: 400, message: '标题和音频URL不能为空' });
    }
    
    const result = await query(
      `INSERT INTO audio_guides (spot_id, spot_name, title, description, audio_url, duration, script, cover, sort, status, create_time, update_time) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())`,
      [spot_id || null, spot_name || '', title, description || '', audio_url, duration || 0, script || '', cover || '', sort || 0, status !== undefined ? status : 1]
    );
    
    const rows = await query('SELECT * FROM audio_guides WHERE id = ?', [result.insertId]);
    res.json({ code: 0, message: '添加成功', data: rows[0] });
  } catch (error) {
    console.error('创建语音导览失败:', error);
    res.status(500).json({ code: 500, message: '创建失败' });
  }
});

// PUT /api/audio-guide/:id - 更新语音导览
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    const { spot_id, spot_name, title, description, audio_url, duration, script, cover, sort, status } = req.body;
    
    await query(
      `UPDATE audio_guides 
       SET spot_id=?, spot_name=?, title=?, description=?, audio_url=?, duration=?, script=?, cover=?, sort=?, status=?, update_time=NOW() 
       WHERE id=?`,
      [spot_id || null, spot_name || '', title || '', description || '', audio_url || '', duration || 0, script || '', cover || '', sort || 0, status !== undefined ? status : 1, id]
    );
    
    const rows = await query('SELECT * FROM audio_guides WHERE id = ?', [id]);
    res.json({ code: 0, message: '更新成功', data: rows[0] });
  } catch (error) {
    console.error('更新语音导览失败:', error);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

// DELETE /api/audio-guide/:id - 删除语音导览
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { id } = req.params;
    await query('DELETE FROM audio_guides WHERE id = ?', [id]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    console.error('删除语音导览失败:', error);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
