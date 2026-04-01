const express = require('express');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();
router.use(authMiddleware);

let users = [
  { id: 1, username: '张三', phone: '138****8888', email: 'zhangsan@example.com', orders: 12, balance: 500, status: 'active', createTime: '2026-01-15 10:30:00' },
  { id: 2, username: '李四', phone: '139****9999', email: 'lisi@example.com', orders: 8, balance: 200, status: 'active', createTime: '2026-02-20 14:20:00' },
  { id: 3, username: '王五', phone: '137****7777', email: 'wangwu@example.com', orders: 5, balance: 0, status: 'active', createTime: '2026-03-01 09:15:00' },
  { id: 4, username: '赵六', phone: '136****6666', email: 'zhaoliu@example.com', orders: 3, balance: 100, status: 'disabled', createTime: '2026-03-10 16:45:00' }
];

router.get('/', async (req, res) => {
  try {
    const { page = 1, pageSize = 10, keyword = '' } = req.query;

    let filtered = [...users];
    if (keyword) {
      filtered = filtered.filter(u => u.username.includes(keyword) || u.phone.includes(keyword));
    }

    const total = filtered.length;
    const start = (page - 1) * pageSize;
    const data = filtered.slice(start, start + parseInt(pageSize));

    res.json({ code: 0, data: { list: data, total } });
  } catch (e) {
    console.error('GET /users error:', e);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const user = users.find(u => u.id === parseInt(req.params.id));
    if (!user) {
      return res.status(404).json({ code: 404, message: '用户不存在' });
    }
    res.json({ code: 0, data: user });
  } catch (e) {
    console.error('GET /users/:id error:', e);
    res.status(500).json({ code: 500, message: '查询失败' });
  }
});

router.put('/:id/status', async (req, res) => {
  try {
    const index = users.findIndex(u => u.id === parseInt(req.params.id));
    if (index === -1) {
      return res.status(404).json({ code: 404, message: '用户不存在' });
    }

    users[index].status = req.body.status;
    res.json({ code: 0, message: '状态已更新', data: users[index] });
  } catch (e) {
    console.error('PUT /users/:id/status error:', e);
    res.status(500).json({ code: 500, message: '更新失败' });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    const index = users.findIndex(u => u.id === parseInt(req.params.id));
    if (index === -1) {
      return res.status(404).json({ code: 404, message: '用户不存在' });
    }
    users.splice(index, 1);
    res.json({ code: 0, message: '删除成功' });
  } catch (e) {
    console.error('DELETE /users/:id error:', e);
    res.status(500).json({ code: 500, message: '删除失败' });
  }
});

module.exports = router;
