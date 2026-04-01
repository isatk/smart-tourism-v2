const express = require('express');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();
router.use(authMiddleware);

router.get('/stats', (req, res) => {
  res.json({
    code: 0,
    data: {
      users: { total: 12580, today: 56, growth: 12.5 },
      orders: { total: 38520, today: 256, growth: 8.3 },
      revenue: { total: 2580000, today: 38520, growth: 15.2 },
      pending: { total: 23, growth: -5.1 }
    }
  });
});

router.get('/trend', (req, res) => {
  const days = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  const orders = [120, 180, 150, 200, 250, 320, 380];
  const revenue = [12000, 18000, 15000, 22000, 28000, 35000, 42000];

  res.json({
    code: 0,
    data: {
      days,
      orders,
      revenue
    }
  });
});

router.get('/distribution', (req, res) => {
  res.json({
    code: 0,
    data: [
      { name: '景点门票', value: 580 },
      { name: '酒店预订', value: 320 },
      { name: '餐饮消费', value: 200 },
      { name: '其他', value: 100 }
    ]
  });
});

router.get('/hot-spots', (req, res) => {
  res.json({
    code: 0,
    data: [
      { name: '故宫博物院', visits: 15800, orders: 1256 },
      { name: '八达岭长城', visits: 12600, orders: 980 },
      { name: '颐和园', visits: 10200, orders: 756 },
      { name: '天坛公园', visits: 8500, orders: 520 },
      { name: '圆明园', visits: 7200, orders: 410 }
    ]
  });
});

router.get('/recent-orders', (req, res) => {
  res.json({
    code: 0,
    data: [
      { orderNo: 'ORD20260324001', userName: '张三', amount: 120, status: 'pending', statusText: '待支付', createTime: '2026-03-24 10:30:00' },
      { orderNo: 'ORD20260324002', userName: '李四', amount: 2580, status: 'paid', statusText: '已支付', createTime: '2026-03-24 09:15:00' },
      { orderNo: 'ORD20260324003', userName: '王五', amount: 600, status: 'used', statusText: '已完成', createTime: '2026-03-23 18:20:00' },
      { orderNo: 'ORD20260324004', userName: '赵六', amount: 200, status: 'refund', statusText: '已退款', createTime: '2026-03-23 14:30:00' }
    ]
  });
});



// 补充缺失的路由（兼容前端）
router.get('/income', (req, res) => {
  res.json({
    code: 0,
    data: {
      users: { total: 12580, today: 56, growth: 12.5 },
      orders: { total: 38520, today: 256, growth: 8.3 },
      revenue: { total: 2580000, today: 38520, growth: 15.2 },
      pending: { total: 23, growth: -5.1 }
    }
  });
});

router.get('/revenue', (req, res) => {
  res.json({
    code: 0,
    data: {
      total: 2580000,
      today: 38520,
      growth: 15.2,
      trend: [12000, 18000, 15000, 22000, 28000, 35000, 42000]
    }
  });
});

module.exports = router;
