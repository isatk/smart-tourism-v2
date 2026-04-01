const express = require('express');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();
router.use(authMiddleware);

router.get('/export/orders', (req, res) => {
  const orders = [
    { orderNo: 'ORD20260324001', userName: '张三', type: '景点门票', itemName: '故宫博物院门票 × 2', amount: 120, status: '待支付', createTime: '2026-03-24 10:30:00' },
    { orderNo: 'ORD20260323001', userName: '李四', type: '酒店预订', itemName: '北京王府半岛酒店 × 1晚', amount: 2580, status: '已支付', createTime: '2026-03-23 15:20:00' },
    { orderNo: 'ORD20260322001', userName: '王五', type: '餐饮消费', itemName: '全聚德烤鸭店 × 3人', amount: 600, status: '已完成', createTime: '2026-03-22 11:00:00' }
  ];

  const headers = ['订单号', '用户名', '类型', '订单内容', '金额', '状态', '下单时间'];
  const csvContent = [
    headers.join(','),
    ...orders.map(order => [
      order.orderNo,
      order.userName,
      order.type,
      order.itemName,
      order.amount,
      order.status,
      order.createTime
    ].join(','))
  ].join('\n');

  res.setHeader('Content-Type', 'text/csv');
  res.setHeader('Content-Disposition', 'attachment; filename=orders.csv');
  res.send(csvContent);
});

router.get('/export/users', (req, res) => {
  const users = [
    { id: 1, username: '张三', phone: '138****8888', email: 'zhangsan@example.com', orders: 12, balance: 500, createTime: '2026-01-15' },
    { id: 2, username: '李四', phone: '139****9999', email: 'lisi@example.com', orders: 8, balance: 200, createTime: '2026-02-20' },
    { id: 3, username: '王五', phone: '137****7777', email: 'wangwu@example.com', orders: 5, balance: 0, createTime: '2026-03-01' }
  ];

  const headers = ['ID', '用户名', '手机号', '邮箱', '订单数', '余额', '注册时间'];
  const csvContent = [
    headers.join(','),
    ...users.map(user => [
      user.id,
      user.username,
      user.phone,
      user.email,
      user.orders,
      user.balance,
      user.createTime
    ].join(','))
  ].join('\n');

  res.setHeader('Content-Type', 'text/csv');
  res.setHeader('Content-Disposition', 'attachment; filename=users.csv');
  res.send(csvContent);
});

router.get('/export/revenue', (req, res) => {
  const { startDate, endDate } = req.query;
  
  const revenue = [
    { date: '2026-03-20', attraction: 8500, hotel: 12000, restaurant: 4500, total: 25000 },
    { date: '2026-03-21', attraction: 9200, hotel: 13500, restaurant: 5300, total: 28000 },
    { date: '2026-03-22', attraction: 8800, hotel: 12800, restaurant: 4800, total: 26400 },
    { date: '2026-03-23', attraction: 9800, hotel: 14200, restaurant: 5600, total: 29600 },
    { date: '2026-03-24', attraction: 10500, hotel: 15000, restaurant: 6200, total: 31700 }
  ];

  const headers = ['日期', '门票收入', '酒店收入', '餐饮收入', '总收入'];
  const csvContent = [
    headers.join(','),
    ...revenue.map(item => [
      item.date,
      item.attraction,
      item.hotel,
      item.restaurant,
      item.total
    ].join(','))
  ].join('\n');

  res.setHeader('Content-Type', 'text/csv');
  res.setHeader('Content-Disposition', 'attachment; filename=revenue.csv');
  res.send(csvContent);
});

module.exports = router;
