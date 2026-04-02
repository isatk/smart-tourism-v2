# 微信小程序智慧旅游综合服务平台
# 安全审计报告 & 业务逻辑审计报告

---

**文档信息**

| 属性 | 内容 |
|------|------|
| 项目名称 | 微信小程序智慧旅游综合服务平台 |
| 审计类型 | 安全审计 + 业务逻辑审计 |
| 审计日期 | 2026-03-29 |
| 审计范围 | 全栈代码（前端/后端/数据库） |
| 风险评估 | 高危 × 7, 中危 × 12, 低危 × 8 |

---

## 审计摘要

### 🔴 高危漏洞（必须立即修复）

| # | 漏洞名称 | 风险等级 | 文件位置 |
|---|----------|----------|----------|
| H1 | **IDOR订单越权访问** | 🔴 高危 | `routes/orders.js` |
| H2 | **IDOR订单操作（确认/退款/删除）** | 🔴 高危 | `routes/orders.js` |
| H3 | **核销日志未授权访问** | 🔴 高危 | `routes/verify.js` |
| H4 | **JWT密钥硬编码泄漏** | 🔴 高危 | `middleware/auth.js`, `routes/user-api.js` |
| H5 | **无登录尝试限制（暴力破解）** | 🔴 高危 | `routes/user-api.js` |
| H6 | **支付逻辑可伪造** | 🔴 高危 | `routes/orders.js` |
| H7 | **多商户支持缺失** | 🔴 高危 | 数据库设计 |

### 🟠 中危漏洞（尽快修复）

| # | 漏洞名称 | 风险等级 | 文件位置 |
|---|----------|----------|----------|
| M1 | SQL注入潜在风险 | 🟠 中危 | `routes/*.js` |
| M2 | XSS输出未转义 | 🟠 中危 | 前端WXML |
| M3 | 敏感数据日志泄漏 | 🟠 中危 | 多处console.log |
| M4 | 硬编码IP地址 | 🟠 中危 | `api.js`, `app.js` |
| M5 | 文件上传路径遍历 | 🟠 中危 | `routes/upload.js` |
| M6 | 订单状态流转不完整 | 🟠 中危 | `routes/orders.js` |
| M7 | 退款逻辑不完整 | 🟠 中危 | `routes/orders.js` |
| M8 | 用户枚举攻击 | 🟠 中危 | `routes/user-api.js` |
| M9 | 管理员密码弱加密 | 🟠 中危 | `middleware/auth.js` |
| M10 | CORS配置过宽 | 🟠 中危 | `app-user.js` |
| M11 | 错误信息泄露 | 🟠 中危 | 全局 |
| M12 | 缺乏请求大小限制 | 🟠 中危 | `app-user.js` |

### 🟡 低危/提示

| # | 问题名称 | 风险等级 | 文件位置 |
|---|----------|----------|----------|
| L1 | Mock模式生产泄露 | 🟡 低危 | `api.js` |
| L2 | 缺乏安全响应头 | 🟡 低危 | `app-user.js` |
| L3 | 数据库密码空值 | 🟡 低危 | `db/database.js` |
| L4 | Token有效期过长 | 🟡 低危 | `middleware/auth.js` |
| L5 | 无操作日志审计 | 🟡 低危 | 全局 |
| L6 | 缺乏参数校验 | 🟡 低危 | 多处 |
| L7 | 异常未捕获处理 | 🟡 低危 | 多个async函数 |
| L8 | 前端路由未鉴权 | 🟡 低危 | 小程序页面 |

---

## 一、安全漏洞详细分析

---

### 🔴 H1: IDOR订单越权访问

#### 漏洞信息

| 属性 | 内容 |
|------|------|
| **漏洞ID** | H1 |
| **风险等级** | 🔴 高危 |
| **漏洞类型** | IDOR (Insecure Direct Object Reference) |
| **影响范围** | 所有登录用户 |

#### 漏洞位置

```
文件: admin-server/src/routes/orders.js
行号: 37-46
```

```javascript
router.get('/:id', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM orders WHERE id = ?', [req.params.id]);
    // ❌ 没有任何用户验证，任何登录用户可以查看任意订单
    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});
```

#### 漏洞描述

攻击者登录后可以通过遍历订单ID访问其他用户的订单详情，导致：
- 订单信息泄露（包含手机号、地址等敏感信息）
- 泄露商业数据（订单量、交易额等）

#### 攻击示例

```bash
# 用户A（user_id=1）登录后获取Token
# 然后可以访问用户B（user_id=2）的订单
curl -X GET "http://api.example.com/orders/123" \
  -H "Authorization: Bearer <userA_token>"
```

#### 修复方案

```javascript
// ✅ 修复后的代码
router.get('/:id', authMiddleware, async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.userId; // 从JWT获取当前用户ID

    // 必须验证订单属于当前用户
    const rows = await query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }
    res.json({ code: 0, data: rows[0] });
  } catch (error) {
    console.error('查询订单失败:', error);
    res.status(500).json({ code: 500, message: '服务器错误' });
  }
});
```

#### 业务影响

- 用户隐私泄露
- 可能被竞争对手利用获取商业情报
- 违反《个人信息保护法》

---

### 🔴 H2: IDOR订单操作越权

#### 漏洞位置

```
文件: admin-server/src/routes/orders.js
行号: 48-73
```

```javascript
// ❌ 所有操作都缺少用户验证

router.put('/:id/confirm', async (req, res) => {
  await query("UPDATE orders SET status = 'paid', pay_time = NOW() WHERE id = ?", [req.params.id]);
  // 任何用户都可以确认任意订单！
});

router.put('/:id/refund', async (req, res) => {
  await query("UPDATE orders SET status = 'refund' WHERE id = ?", [req.params.id]);
  // 任何用户都可以退款任意订单！严重支付漏洞！
});

router.delete('/:id', async (req, res) => {
  await query('DELETE FROM orders WHERE id = ?', [req.params.id]);
  // 任何用户都可以删除任意订单！
});
```

#### 修复方案

```javascript
// ✅ 所有操作必须验证订单所有权
router.put('/:id/confirm', authMiddleware, async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.userId;

    // 验证订单属于当前用户
    const [order] = await query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    );

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 验证订单状态
    if (order.status !== 'pending') {
      return res.status(400).json({ code: 400, message: '只有待支付订单可以确认' });
    }

    await query(
      "UPDATE orders SET status = 'paid', pay_time = NOW() WHERE id = ? AND user_id = ?",
      [orderId, userId]
    );

    const [updated] = await query('SELECT * FROM orders WHERE id = ?', [orderId]);
    res.json({ code: 0, message: '订单已确认', data: updated });
  } catch (error) {
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

router.put('/:id/refund', authMiddleware, async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.userId;

    // 验证订单
    const [order] = await query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    );

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 只有已支付的订单可以退款
    if (order.status !== 'paid') {
      return res.status(400).json({ code: 400, message: '只有已支付的订单可以退款' });
    }

    // 实际退款逻辑（需要调用支付平台API）
    // await wxPay.refund(order);

    await query(
      "UPDATE orders SET status = 'refund', refund_time = NOW() WHERE id = ? AND user_id = ?",
      [orderId, userId]
    );

    res.json({ code: 0, message: '退款申请已提交', data: null });
  } catch (error) {
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.userId;

    // 只能删除自己的订单
    const [order] = await query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    );

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 未支付的订单才能删除
    if (order.status !== 'pending' && order.status !== 'cancelled') {
      return res.status(400).json({ code: 400, message: '只能删除待支付或已取消的订单' });
    }

    await query('DELETE FROM orders WHERE id = ? AND user_id = ?', [orderId, userId]);
    res.json({ code: 0, message: '删除成功' });
  } catch (error) {
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});
```

#### 业务影响

- **严重**：攻击者可非法退款，导致资金损失
- 用户可删除他人订单
- 完全破坏订单完整性

---

### 🔴 H3: 核销日志未授权访问

#### 漏洞位置

```javascript
// 文件: routes/verify.js
// ❌ 没有使用 authMiddleware

router.get('/logs', async (req, res) => {
  // 任何人可以直接访问核销日志
  const orders = await query('SELECT * FROM orders WHERE status = "used" ...');
  res.json({ code: 0, data: { list } });
});
```

#### 修复方案

```javascript
router.get('/logs', authMiddleware, async (req, res) => {
  // 验证用户权限（管理员或商户）
  if (req.user.role !== 'admin' && req.user.role !== 'merchant') {
    return res.status(403).json({ code: 403, message: '权限不足' });
  }
  // ... 日志查询逻辑
});
```

---

### 🔴 H4: JWT密钥硬编码

#### 漏洞位置

```javascript
// 文件: routes/user-api.js
const JWT_SECRET = process.env.JWT_SECRET || 'tourist_user_secret_key_2026';
//                                                           ^^^^^^^^^^^^^^^^^^^^^^
//                                                           硬编码密钥！

// 文件: middleware/auth.js
const JWT_SECRET = process.env.JWT_SECRET || 'dev_only_fallback_change_in_production';
```

#### 风险

- 代码泄露 = JWT密钥泄露
- 攻击者可伪造任意用户Token

#### 修复方案

```javascript
// ✅ 必须从环境变量读取，不提供任何默认值
const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) {
  console.error('FATAL: JWT_SECRET environment variable is required');
  process.exit(1);
}

// 生产环境启动时验证
if (process.env.NODE_ENV === 'production') {
  if (JWT_SECRET.length < 32) {
    console.error('FATAL: JWT_SECRET must be at least 32 characters');
    process.exit(1);
  }
  if (JWT_SECRET.includes('secret') || JWT_SECRET.includes('password')) {
    console.error('FATAL: JWT_SECRET contains common words');
    process.exit(1);
  }
}
```

---

### 🔴 H5: 无登录尝试限制

#### 漏洞位置

```javascript
// 文件: routes/user-api.js
router.post('/user/login', async (req, res) => {
  // ❌ 没有限制，攻击者可暴力破解密码
  const validPassword = await bcrypt.compare(password, user.password);
});
```

#### 修复方案

```javascript
const rateLimit = require('express-rate-limit');
const RedisStore = require('rate-limit-redis');

// Redis存储实现分布式限流
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15分钟
  max: 5, // 5次尝试
  message: { code: 429, message: '登录尝试次数过多，请15分钟后再试' },
  standardHeaders: true,
  legacyHeaders: false,
  // Redis存储，支持分布式
  store: new RedisStore({
    // ... Redis配置
  })
});

// 应用限流
router.post('/user/login', loginLimiter, async (req, res) => {
  // ... 登录逻辑
});

// 额外保护：账户锁定
const [user] = await query('SELECT * FROM users WHERE phone = ?', [phone]);

if (user.lock_until && new Date(user.lock_until) > new Date()) {
  return res.status(423).json({
    code: 423,
    message: '账户已锁定，请' + calculateRemainingTime(user.lock_until) + '后再试'
  });
}

// 密码错误计数
if (!validPassword) {
  await query(
    'UPDATE users SET login_attempts = login_attempts + 1, lock_until = ? WHERE login_attempts >= 5',
    [new Date(Date.now() + 15 * 60 * 1000)] // 15分钟后解锁
  );
}
```

---

### 🔴 H6: 支付逻辑可伪造

#### 漏洞位置

```javascript
// 文件: routes/orders.js (用户端API)
router.post('/:id/pay', authMiddleware, async (req, res) => {
  // ❌ 只是模拟支付，没有真正调用微信支付
  await query("UPDATE orders SET status = 'paid', pay_time = NOW() ...");
  res.json({ success: true, message: '支付成功' });
});
```

#### 问题

1. 没有调用微信支付统一下单API
2. 没有签名验证
3. 没有支付回调验证
4. 攻击者可以直接创建"已支付"订单

#### 修复方案

```javascript
const wxPay = require('wechat-pay');

router.post('/:id/pay', authMiddleware, async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.userId;

    // 验证订单
    const [order] = await query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    );

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    if (order.status !== 'pending') {
      return res.status(400).json({ code: 400, message: '订单状态不允许支付' });
    }

    // 调用微信支付统一下单
    const wxPayParams = {
      body: order.item_name,
      out_trade_no: order.order_no,
      total_fee: Math.round(order.actual_price * 100), // 分
      spbill_create_ip: req.ip,
      notify_url: process.env.WX_PAY_NOTIFY_URL,
      trade_type: 'JSAPI',
      openid: req.user.openid // 需要用户授权获取
    };

    const wxOrder = await wxPay.unifiedOrder(wxPayParams);

    // 返回支付参数给小程序
    const payParams = {
      timeStamp: String(Date.now()),
      nonceStr: wxOrder.nonce_str,
      package: `prepay_id=${wxOrder.prepay_id}`,
      signType: 'MD5',
      paySign: wxPay.sign(params) // 必须签名
    };

    res.json({ code: 0, data: payParams });
  } catch (error) {
    console.error('支付失败:', error);
    res.status(500).json({ code: 500, message: '支付失败，请稍后重试' });
  }
});

// 微信支付回调（必须验证签名）
router.post('/wxpay-notify', async (req, res) => {
  const wxPay = require('wechat-pay');
  const notify = new wxPay.Notification();

  notify.parse(req.body);

  // 验证签名
  if (!notify.checkSignature(req.body)) {
    return res.status(400).send('签名验证失败');
  }

  const { out_trade_no, transaction_id, trade_state } = notify;

  if (trade_state === 'SUCCESS') {
    await query(
      "UPDATE orders SET status = 'paid', pay_time = NOW(), transaction_id = ? WHERE order_no = ?",
      [transaction_id, out_trade_no]
    );
  }

  res.send('SUCCESS');
});
```

---

### 🔴 H7: 多商户支持缺失

#### 问题

数据库设计中**没有商户(merchant)表**，订单表**没有merchant_id字段**，无法支持多商户B2B2C模式。

#### 影响

- 无法区分订单归属
- 无法实现商户结算
- 无法实现商户数据分析

#### 修复方案

```sql
-- 新增商户表
CREATE TABLE `merchants` (
  `id` BIGINT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(200) NOT NULL COMMENT '商户名称',
  `type` VARCHAR(20) NOT NULL COMMENT '类型: attraction/hotel/restaurant',
  `license` VARCHAR(500) COMMENT '营业执照',
  `contact_name` VARCHAR(50) COMMENT '联系人',
  `contact_phone` VARCHAR(20) COMMENT '联系电话',
  `bank_name` VARCHAR(100) COMMENT '开户银行',
  `bank_account` VARCHAR(50) COMMENT '银行账号',
  `settlement_rate` DECIMAL(4,4) DEFAULT 0.0025 COMMENT '结算费率',
  `status` TINYINT DEFAULT 0 COMMENT '状态: 0待审核 1正常 2禁用',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 订单表添加商户ID
ALTER TABLE `orders` ADD COLUMN `merchant_id` BIGINT AFTER `user_id`;

-- 景点/酒店/餐厅表添加商户ID
ALTER TABLE `attractions` ADD COLUMN `merchant_id` BIGINT;
ALTER TABLE `hotels` ADD COLUMN `merchant_id` BIGINT;
ALTER TABLE `restaurants` ADD COLUMN `merchant_id` LONG;
```

---

## 二、业务逻辑审计

---

### 🟠 M6: 订单状态流转不完整

#### 当前状态

```
pending → paid → used
   ↓         ↓
cancelled  refunded
```

#### 问题

1. 没有"已过期"状态
2. 没有"核销中"状态
3. 退款后没有退款时间、退款原因记录
4. 取消订单没有验证时间限制

#### 修复方案

```javascript
// 完整状态机
const ORDER_STATUS = {
  PENDING: 'pending',           // 待支付
  PAID: 'paid',                 // 已支付
  CONFIRMING: 'confirming',   // 核销中(商家确认)
  USED: 'used',                 // 已使用/已核销
  EXPIRED: 'expired',          // 已过期(超时未使用)
  CANCELLED: 'cancelled',      // 用户取消
  REFUNDING: 'refunding',     // 退款中
  REFUNDED: 'refunded',        // 已退款
  REJECTED: 'rejected'        // 退款拒绝
};

// 状态流转规则
const STATUS_TRANSITIONS = {
  [ORDER_STATUS.PENDING]: [ORDER_STATUS.PAID, ORDER_STATUS.CANCELLED, ORDER_STATUS.EXPIRED],
  [ORDER_STATUS.PAID]: [ORDER_STATUS.CONFIRMING, ORDER_STATUS.USED, ORDER_STATUS.EXPIRED, ORDER_STATUS.REFUNDING],
  [ORDER_STATUS.CONFIRMING]: [ORDER_STATUS.USED, ORDER_STATUS.REFUNDING],
  [ORDER_STATUS.USED]: [], // 终态
  [ORDER_STATUS.EXPIRED]: [ORDER_STATUS.REFUNDING], // 只有已支付且过期的才能退款
  [ORDER_STATUS.CANCELLED]: [], // 终态
  [ORDER_STATUS.REFUNDING]: [ORDER_STATUS.REFUNDED, ORDER_STATUS.REJECTED],
  [ORDER_STATUS.REFUNDED]: [], // 终态
  [ORDER_STATUS.REJECTED]: [ORDER_STATUS.PAID] // 拒绝后可重新处理
};

// 状态流转验证
function canTransition(from, to) {
  return STATUS_TRANSITIONS[from]?.includes(to) || false;
}
```

---

### 🟠 M7: 退款逻辑不完整

#### 问题

1. 没有退款原因记录
2. 没有退款金额计算（是否含手续费）
3. 没有退款审核流程
4. 没有实际退款到原支付账户

#### 修复方案

```javascript
router.post('/:id/refund', authMiddleware, async (req, res) => {
  try {
    const { reason, type } = req.body; // reason: 原因, type: user-initiated/admin-initiated

    // 1. 验证订单
    const [order] = await query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    );

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 2. 验证状态
    if (![ORDER_STATUS.PAID, ORDER_STATUS.CONFIRMING, ORDER_STATUS.EXPIRED].includes(order.status)) {
      return res.status(400).json({ code: 400, message: '该订单状态不允许退款' });
    }

    // 3. 退款金额计算
    let refundAmount = order.actual_price;
    let refundFee = 0;

    // 已使用时间计算手续费
    if (order.use_time) {
      const useHours = (Date.now() - new Date(order.use_time)) / 3600000;
      if (useHours < 24) {
        refundFee = refundAmount * 0.1; // 10% 手续费
      }
    }

    refundAmount = refundAmount - refundFee;

    // 4. 创建退款记录
    await query(
      `INSERT INTO refund_requests
       (order_id, user_id, amount, fee, reason, type, status, create_time)
       VALUES (?, ?, ?, ?, ?, ?, 'pending', NOW())`,
      [orderId, userId, refundAmount, refundFee, reason, type]
    );

    // 5. 更新订单状态
    await query(
      "UPDATE orders SET status = 'refunding' WHERE id = ?",
      [orderId]
    );

    // 6. 发送退款申请通知（可选）

    res.json({
      code: 0,
      message: '退款申请已提交',
      data: { refundId, refundAmount, refundFee }
    });
  } catch (error) {
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});
```

---

### 🟠 M8: 用户枚举攻击

#### 问题

```javascript
// 登录失败时提示"手机号或密码错误"
// 但注册时提示"该手机号已注册"
router.post('/user/register', async (req, res) => {
  const existing = await query('SELECT id FROM users WHERE phone = ?', [phone]);
  if (existing.length > 0) {
    return apiError(res, 400, '该手机号已注册，请直接登录'); // 泄露手机号存在
  }
});
```

#### 修复方案

```javascript
// ✅ 统一使用模糊错误信息
router.post('/user/login', async (req, res) => {
  if (!phone || !password) {
    return apiError(res, 400, '手机号或密码错误'); // 不区分是哪个字段错误
  }
  // ...
});

router.post('/user/register', async (req, res) => {
  // 检查手机号格式
  if (!/^1[3-9]\d{9}$/.test(phone)) {
    return apiError(res, 400, '手机号格式不正确');
  }

  // 检查密码强度
  if (password.length < 8) {
    return apiError(res, 400, '密码至少8位');
  }

  // 注册时不说手机号是否已存在
  // 通过发送验证码来验证手机号
  // ...
});
```

---

## 三、代码质量审计

---

### 🟡 L1: Mock模式生产泄露

#### 位置

```javascript
// 文件: tourist-app/utils/api.js
const MOCK = true // ❌ 生产代码中为true会使用Mock数据
```

#### 修复

```javascript
// ✅ 环境判断
const MOCK = process.env.NODE_ENV !== 'production';

// 或通过构建配置
const MOCK = typeof __MINIPROGRAM_ENV__ !== 'undefined';
```

---

### 🟡 L2: 缺乏安全响应头

#### 位置

`app-user.js` 中没有配置安全响应头

#### 修复

```javascript
// 安全响应头
app.use((req, res, next) => {
  res.set({
    'X-Content-Type-Options': 'nosniff',
    'X-Frame-Options': 'SAMEORIGIN',
    'X-XSS-Protection': '1; mode=block',
    'Strict-Transport-Security': 'max-age=31536000; includeSubDomains',
    'Content-Security-Policy': "default-src 'self'",
    'Referrer-Policy': 'no-referrer-when-downgrade'
  });
  next();
});
```

---

### 🟡 L3: 数据库密码空值

#### 位置

```javascript
// 文件: admin-server/src/db/database.js
const dbConfig = {
  password: process.env.DB_PASSWORD || '' // ❌ 默认为空
};
```

#### 修复

```javascript
const dbPassword = process.env.DB_PASSWORD;
if (!dbPassword) {
  console.error('FATAL: DB_PASSWORD environment variable is required');
  process.exit(1);
}
```

---

## 四、小程序端审计

---

### 🟠 前端路由未鉴权

#### 问题

用户可以直接通过URL访问需要登录的页面，没有强制跳转登录

#### 修复方案

```javascript
// app.js
const PAGES_REQUIRE_AUTH = [
  '/pages/orders/orders',
  '/pages/profile/profile',
  '/pages/favorites/favorites',
  '/pages/coupons/coupons',
  '/pages/ticket-wallet/ticket-wallet'
];

// 拦截器
wx.onAppRoute((res) => {
  const path = res.path;
  if (PAGES_REQUIRE_AUTH.some(p => path.includes(p))) {
    const token = wx.getStorageSync('token');
    if (!token) {
      wx.navigateTo({ url: '/pages/login/login' });
    }
  }
});
```

---

### 🟠 硬编码IP地址

#### 位置

```javascript
// tourist-app/utils/api.js
const baseUrl = 'http://192.168.1.69:3001/api' // ❌ 硬编码

// tourist-app/app.js
baseUrl: 'http://192.168.1.69:3001/api' // ❌ 硬编码
```

#### 修复

```javascript
// ✅ 使用动态配置
const getBaseUrl = () => {
  // 开发环境
  if (typeof __wxConfig !== 'undefined') {
    return __wxConfig.envVersion === 'develop'
      ? 'http://localhost:3001/api'
      : 'https://api.yourdomain.com/api';
  }
  // 生产环境
  return 'https://api.yourdomain.com/api';
};
```

---

## 五、完整修复清单

---

### 立即修复（P0）

| # | 问题 | 修复文件 | 工作量 |
|---|------|----------|--------|
| H1 | IDOR订单越权 | `routes/orders.js` | 2小时 |
| H2 | IDOR订单操作 | `routes/orders.js` | 3小时 |
| H3 | 核销日志未授权 | `routes/verify.js` | 1小时 |
| H4 | JWT密钥硬编码 | 全局 | 1小时 |
| H5 | 无登录限制 | `routes/user-api.js` | 2小时 |
| H6 | 支付逻辑伪造 | `routes/orders.js` | 8小时 |
| H7 | 多商户缺失 | 数据库 | 16小时 |

### 尽快修复（P1）

| # | 问题 | 修复文件 | 工作量 |
|---|------|----------|--------|
| M1 | SQL注入 | `routes/*.js` | 4小时 |
| M2 | XSS | 前端WXML | 4小时 |
| M6 | 订单状态 | `routes/orders.js` | 4小时 |
| M7 | 退款逻辑 | `routes/orders.js` | 8小时 |
| M8 | 用户枚举 | `routes/user-api.js` | 1小时 |
| M9 | 管理员密码 | `middleware/auth.js` | 2小时 |
| M10 | CORS配置 | `app-user.js` | 1小时 |

### 优化修复（P2）

| # | 问题 | 工作量 |
|---|------|--------|
| L1 | Mock模式 | 1小时 |
| L2 | 安全响应头 | 2小时 |
| L3 | 数据库密码 | 1小时 |
| L4 | Token有效期 | 1小时 |
| L5 | 操作日志 | 8小时 |

---

## 六、审计结论

### 总体评估

| 维度 | 评分 | 说明 |
|------|------|------|
| 安全性 | ⚠️ 不合格 | 存在7个高危漏洞 |
| 业务逻辑 | ⚠️ 待完善 | 订单流程基本完整但有缺陷 |
| 代码质量 | 🟡 一般 | 存在多处代码质量问题 |
| 数据完整性 | 🟡 一般 | 多商户支持缺失 |
| 兼容性 | 🟢 良好 | 无明显兼容性问题 |

### 是否可上线

**❌ 不可上线**

#### 原因

1. **高危漏洞**：7个高危漏洞必须在上线前修复
2. **支付漏洞**：H6可能导致资金损失
3. **权限漏洞**：H1-H3可能导致用户数据泄露
4. **法律风险**：违反《网络安全法》《个人信息保护法》

### 修复优先级

```
P0 (立即修复) → 预计 32 小时
P1 (尽快修复) → 预计 32 小时
P2 (优化) → 预计 14 小时
─────────────────────────────
总计 → 约 78 小时
```

### 建议

1. **立即停止**任何测试环境之外的部署
2. **优先修复**H1-H6高危漏洞
3. 上线前必须通过**安全评审**
4. 建议进行**渗透测试**

---

## 七、附录

### A. 测试建议

```bash
# 1. IDOR测试
curl -X GET "http://localhost:3001/orders/1" \
  -H "Authorization: Bearer <userA_token>"
# 应该返回403，而不是200或404

# 2. 暴力破解测试
for i in {1..20}; do
  curl -X POST "http://localhost:3001/api/user/login" \
    -d '{"phone":"13800138000","password":"wrong"}'
done
# 第6次应该返回429

# 3. SQL注入测试
curl "http://localhost:3001/orders/1' OR '1'='1"
# 应该返回空或错误，不应该返回所有订单
```

### B. 参考标准

- OWASP Top 10 2021
- 《网络安全法》
- 《个人信息保护法》
- 《信息安全技术 移动互联应用程序安全评估导则》

---

**审计报告完成时间：2026-03-29**
**审计人：AI Security Auditor**
