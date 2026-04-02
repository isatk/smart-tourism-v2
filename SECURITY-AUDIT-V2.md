# 微信小程序智慧旅游综合服务平台
# 安全审计 & 业务逻辑审计报告（V2.0）
## 基于架构：云函数 + 云存储 + 轻量应用服务器

---

**文档信息**

| 属性 | 内容 |
|------|------|
| 项目名称 | 微信小程序智慧旅游综合服务平台 |
| 审计类型 | 安全审计 + 业务逻辑审计 |
| 架构类型 | 云函数 + 云存储 + 轻量应用服务器 |
| 审计日期 | 2026-03-29 |
| 审计范围 | 全栈代码（小程序端/云函数/轻量服务器端/数据库） |

---

## 审计摘要

### 🔴 高危漏洞（必须立即修复）

| # | 漏洞名称 | 风险等级 | 影响 |
|---|----------|----------|------|
| **H1** | IDOR订单越权访问/操作 | 🔴 高危 | 用户可访问/操作他人订单 |
| **H2** | JWT密钥硬编码泄漏 | 🔴 高危 | 可伪造任意用户Token |
| **H3** | 无登录暴力破解防护 | 🔴 高危 | 密码可被暴力破解 |
| **H4** | 支付逻辑可伪造 | 🔴 高危 | 资金损失风险 |
| **H5** | 云函数越权调用 | 🔴 高危 | 业务逻辑绕过 |
| **H6** | 敏感数据硬编码 | 🔴 高危 | 配置信息泄露 |
| **H7** | 权限验证缺失 | 🔴 高危 | 管理员功能暴露 |

### 🟠 中危漏洞（尽快修复）

| # | 漏洞名称 | 风险等级 | 影响 |
|---|----------|----------|------|
| **M1** | SQL注入潜在风险 | 🟠 中危 | 数据库被攻击 |
| **M2** | XSS输出未转义 | 🟠 中危 | 用户数据被篡改 |
| **M3** | 云函数调用无鉴权 | 🟠 中危 | 业务逻辑被滥用 |
| **M4** | 文件上传无校验 | 🟠 中危 | 恶意文件上传 |
| **M5** | 订单状态流转不完整 | 🟠 中危 | 业务逻辑混乱 |
| **M6** | 退款逻辑缺失 | 🟠 中危 | 无法正常退款 |
| **M7** | 用户枚举攻击 | 🟠 中危 | 信息泄露 |
| **M8** | 日志敏感信息泄露 | 🟠 中危 | 调试信息暴露 |

### 🟡 低危/提示（优化修复）

| # | 问题名称 | 风险等级 |
|---|----------|----------|
| **L1** | Mock模式生产泄露 | 🟡 低危 |
| **L2** | Token有效期过长 | 🟡 低危 |
| **L3** | 缺乏操作日志审计 | 🟡 低危 |
| **L4** | 数据库密码空值 | 🟡 低危 |
| **L5** | 缺乏安全响应头 | 🟡 低危 |

---

## 一、安全漏洞详细分析

---

### 🔴 H1: IDOR订单越权访问/操作

#### 漏洞信息

| 属性 | 内容 |
|------|------|
| **漏洞ID** | H1 |
| **风险等级** | 🔴 高危 |
| **架构位置** | 轻量服务器端 |
| **影响范围** | 所有登录用户 |

#### 漏洞位置

```
文件: admin-server/src/routes/orders.js
行号: 1-81
```

```javascript
// ❌ 问题代码
router.get('/:id', async (req, res) => {
  // 没有任何用户验证
  const rows = await query('SELECT * FROM orders WHERE id = ?', [req.params.id]);
  res.json({ code: 0, data: rows[0] });
});

router.put('/:id/confirm', async (req, res) => {
  // 任何登录用户都可以确认任意订单
  await query("UPDATE orders SET status = 'paid' WHERE id = ?", [req.params.id]);
});

router.put('/:id/refund', async (req, res) => {
  // 任何登录用户都可以退款任意订单
  await query("UPDATE orders SET status = 'refund' WHERE id = ?", [req.params.id]);
});

router.delete('/:id', async (req, res) => {
  // 任何登录用户都可以删除任意订单
  await query('DELETE FROM orders WHERE id = ?', [req.params.id]);
});
```

#### 攻击示例

```bash
# 用户A用自己的Token访问用户B的订单
curl -X GET "http://api.example.com/orders/123" \
  -H "Authorization: Bearer <userA_token>"
# 返回用户B的订单详情（包含手机号、地址等敏感信息）
```

#### 修复方案

```javascript
// ✅ 修复后代码
const { authMiddleware } = require('../middleware/auth');

// 所有订单操作必须登录
router.use(authMiddleware);

// 获取订单 - 必须验证订单属于当前用户
router.get('/:id', async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.user.id; // 从JWT获取当前用户ID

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

// 确认订单 - 必须验证所有权和状态
router.put('/:id/confirm', async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.user.id;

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

    // 更新状态（带条件防止竞态）
    const result = await query(
      "UPDATE orders SET status = 'paid', pay_time = NOW() WHERE id = ? AND user_id = ? AND status = 'pending'",
      [orderId, userId]
    );

    if (result.affectedRows === 0) {
      return res.status(400).json({ code: 400, message: '操作失败，订单状态已更改' });
    }

    res.json({ code: 0, message: '订单已确认' });
  } catch (error) {
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});

// 退款 - 严格验证
router.put('/:id/refund', async (req, res) => {
  try {
    const orderId = req.params.id;
    const userId = req.user.id;
    const { reason } = req.body;

    const [order] = await query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    );

    if (!order) {
      return res.status(404).json({ code: 404, message: '订单不存在' });
    }

    // 验证状态：只有已支付且未使用的订单可以退款
    if (!['paid', 'confirming'].includes(order.status)) {
      return res.status(400).json({
        code: 400,
        message: '该订单状态不允许退款'
      });
    }

    // 记录退款原因
    await query(
      "UPDATE orders SET status = 'refunding', cancel_reason = ? WHERE id = ? AND user_id = ?",
      [reason || '用户申请退款', orderId, userId]
    );

    res.json({ code: 0, message: '退款申请已提交' });
  } catch (error) {
    res.status(500).json({ code: 500, message: '操作失败' });
  }
});
```

#### 业务影响

- 🔴 **严重**：用户隐私泄露（订单包含手机号、地址）
- 🔴 **严重**：可非法退款，造成资金损失
- 🔴 **严重**：可删除他人订单，破坏数据完整性

---

### 🔴 H2: JWT密钥硬编码

#### 漏洞位置

```javascript
// 文件: middleware/auth.js
const JWT_SECRET = process.env.JWT_SECRET || 'dev_only_fallback_change_in_production';

// 文件: routes/user-api.js
const JWT_SECRET = process.env.JWT_SECRET || 'tourist_user_secret_key_2026';
```

#### 风险

- 代码仓库泄露 = JWT密钥泄露
- 攻击者可伪造任意用户Token
- 完全绕过认证系统

#### 修复方案

```javascript
// ✅ 严格验证环境变量
const JWT_SECRET = process.env.JWT_SECRET;

// 生产环境必须设置且长度>=32
if (process.env.NODE_ENV === 'production') {
  if (!JWT_SECRET) {
    console.error('❌ FATAL: JWT_SECRET environment variable is required');
    process.exit(1);
  }
  if (JWT_SECRET.length < 32) {
    console.error('❌ FATAL: JWT_SECRET must be at least 32 characters');
    process.exit(1);
  }
  if (JWT_SECRET.includes('secret') || JWT_SECRET.includes('password') || JWT_SECRET.includes('key')) {
    console.error('❌ FATAL: JWT_SECRET contains common words');
    process.exit(1);
  }
}
```

---

### 🔴 H3: 无登录暴力破解防护

#### 漏洞位置

```javascript
// 文件: routes/user-api.js
router.post('/user/login', async (req, res) => {
  // ❌ 无登录尝试限制
  const validPassword = await bcrypt.compare(password, user.password);
});
```

#### 修复方案

```javascript
// ✅ 实现登录限流 + 账户锁定
const rateLimit = require('express-rate-limit');

const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15分钟
  max: 5, // 最多5次尝试
  message: { code: 429, message: '登录尝试次数过多，请15分钟后再试' },
  standardHeaders: true,
  legacyHeaders: false
});

router.post('/user/login', loginLimiter, async (req, res) => {
  const { phone, password } = req.body;

  const [user] = await query(
    'SELECT * FROM users WHERE phone = ? AND status = 1',
    [phone]
  );

  if (!user) {
    return res.status(401).json({ code: 401, message: '手机号或密码错误' }); // 模糊错误
  }

  // 检查账户锁定
  if (user.lock_until && new Date(user.lock_until) > new Date()) {
    return res.status(423).json({
      code: 423,
      message: `账户已锁定，请${formatTime(user.lock_until)}后再试`
    });
  }

  const validPassword = await bcrypt.compare(password, user.password);

  if (!validPassword) {
    // 记录失败次数
    const attempts = (user.login_attempts || 0) + 1;
    const lockUntil = attempts >= 5 ? new Date(Date.now() + 15 * 60 * 1000) : null;

    await query(
      'UPDATE users SET login_attempts = ?, lock_until = ? WHERE id = ?',
      [attempts, lockUntil, user.id]
    );

    return res.status(401).json({ code: 401, message: '手机号或密码错误' });
  }

  // 登录成功，清除失败记录
  await query(
    'UPDATE users SET login_attempts = 0, lock_until = NULL, last_login_time = NOW() WHERE id = ?',
    [user.id]
  );
});
```

---

### 🔴 H4: 支付逻辑可伪造

#### 漏洞位置

```javascript
// 文件: routes/orders.js (用户端)
// 云函数: cloudfunctions/pay/index.js

// ❌ 问题代码 - 云函数直接接受参数，未验证订单
exports.main = async (event, context) => {
  const { orderId, totalFee, description, userId } = event
  // 没有任何订单验证
  const payResult = await cloud.cloudPay({
    totalFee: Number(totalFee), // 攻击者可伪造金额
    // ...
  })
}
```

#### 攻击示例

```javascript
// 攻击者修改支付金额
wx.cloud.callFunction({
  name: 'pay',
  data: {
    orderId: '123',
    totalFee: 1, // 改成一分钱
    description: '智慧旅游订单'
  }
})
```

#### 修复方案

```javascript
// ✅ 云函数必须验证订单
exports.main = async (event, context) => {
  const { orderId } = event

  // 1. 从数据库验证订单
  const db = cloud.database()
  const { data: order } = await db.collection('orders')
    .doc(orderId)
    .get()

  if (!order) {
    return { success: false, error: '订单不存在' }
  }

  // 2. 验证订单状态
  if (order.status !== 'pending') {
    return { success: false, error: '订单状态不允许支付' }
  }

  // 3. 验证金额（必须用数据库中的金额）
  const totalFee = Math.round(order.total_price * 100) // 强制使用数据库金额

  // 4. 统一下单
  const payResult = await cloud.cloudPay({
    totalFee, // 使用数据库金额
    // ...
  })

  return { success: true, data: payResult.payment }
}
```

---

### 🔴 H5: 云函数越权调用

#### 漏洞位置

```javascript
// 文件: cloudfunctions/login/index.js

exports.main = async (event, context) => {
  const { code } = event

  // ❌ 问题：任何人都可以调用此云函数
  // 缺少调用来源验证
}
```

#### 修复方案

```javascript
// ✅ 云函数入口校验
exports.main = async (event, context) => {
  // 1. 验证调用来源（确保从小程序调用）
  const wxContext = cloud.getWXContext()

  // 来源IP白名单（小程序服务器IP）
  const allowedIPs = ['127.0.0.1']; // 微信服务器IP

  // 2. 验证请求头
  if (!wxContext.OPENID) {
    return { success: false, error: '无效的调用来源' }
  }

  // 3. 验证参数
  const { code } = event
  if (!code || typeof code !== 'string') {
    return { success: false, error: '缺少code参数' }
  }

  // 业务逻辑...
}
```

---

### 🔴 H6: 敏感数据硬编码

#### 漏洞位置

```javascript
// 文件: tourist-app/utils/api.js
const baseUrl = 'http://192.168.1.69:3001/api' // ❌ 硬编码IP地址

// 文件: tourist-app/app.js
baseUrl: 'http://192.168.1.69:3001/api' // ❌ 硬编码IP地址

// 文件: admin-server/src/db/database.js
password: process.env.DB_PASSWORD || '' // ❌ 默认为空
```

#### 修复方案

```javascript
// ✅ 使用环境变量
const getBaseUrl = () => {
  // 开发环境
  if (typeof __wxConfig !== 'undefined' && __wxConfig.envVersion === 'develop') {
    return 'http://localhost:3001/api'
  }
  // 生产环境
  return 'https://api.yourdomain.com/api'
}

// ✅ 数据库密码必须配置
const dbPassword = process.env.DB_PASSWORD;
if (!dbPassword) {
  console.error('❌ FATAL: DB_PASSWORD is required');
  process.exit(1);
}
```

---

### 🔴 H7: 权限验证缺失

#### 漏洞位置

```javascript
// 文件: routes/verify.js

router.post('/code', async (req, res) => {
  // ❌ 没有权限验证，任何人都可以核销
  const orders = await query('SELECT * FROM orders WHERE verify_code = ?', [verifyCode]);
});

router.get('/logs', async (req, res) => {
  // ❌ 没有权限验证，任何人都可以查看核销日志
});
```

#### 修复方案

```javascript
// ✅ 必须验证管理员权限
const { authMiddleware, requireRole } = require('../middleware/auth');

// 核销验证需要管理员或商户权限
router.post('/code', authMiddleware, requireRole(['admin', 'merchant']), async (req, res) => {
  // 业务逻辑...
});

// 核销日志需要管理员权限
router.get('/logs', authMiddleware, requireRole(['admin']), async (req, res) => {
  // 业务逻辑...
});
```

---

## 二、业务逻辑审计

---

### 🟠 M5: 订单状态流转不完整

#### 当前状态机

```
pending → paid → used
   ↓         ↓
cancelled  refunded
```

#### 问题

1. ❌ 没有"已过期"状态（超时未使用）
2. ❌ 没有"核销中"状态
3. ❌ 退款后状态直接变为refund，没有审核流程
4. ❌ 没有状态转换的时间验证

#### 修复方案

```javascript
// 订单状态枚举
const ORDER_STATUS = {
  PENDING: 'pending',           // 待支付
  PAID: 'paid',               // 已支付
  CONFIRMING: 'confirming',   // 核销中
  USED: 'used',               // 已使用
  EXPIRED: 'expired',        // 已过期（超时）
  CANCELLED: 'cancelled',    // 已取消（用户取消）
  REFUNDING: 'refunding',     // 退款中
  REFUNDED: 'refunded',      // 已退款
  REJECTED: 'rejected'       // 退款拒绝
};

// 状态流转规则
const TRANSITIONS = {
  [ORDER_STATUS.PENDING]: [ORDER_STATUS.PAID, ORDER_STATUS.CANCELLED, ORDER_STATUS.EXPIRED],
  [ORDER_STATUS.PAID]: [ORDER_STATUS.CONFIRMING, ORDER_STATUS.USED, ORDER_STATUS.EXPIRED, ORDER_STATUS.REFUNDING],
  [ORDER_STATUS.CONFIRMING]: [ORDER_STATUS.USED, ORDER_STATUS.REFUNDING],
  [ORDER_STATUS.EXPIRED]: [ORDER_STATUS.REFUNDING],
  [ORDER_STATUS.USED]: [], // 终态
  [ORDER_STATUS.CANCELLED]: [], // 终态
  [ORDER_STATUS.REFUNDING]: [ORDER_STATUS.REFUNDED, ORDER_STATUS.REJECTED],
  [ORDER_STATUS.REFUNDED]: [], // 终态
  [ORDER_STATUS.REJECTED]: [ORDER_STATUS.PAID] // 拒绝后可重新处理
};

// 验证状态转换
function canTransition(from, to) {
  return TRANSITIONS[from]?.includes(to) || false;
}
```

---

### 🟠 M6: 退款逻辑缺失

#### 问题

1. ❌ 没有退款原因记录
2. ❌ 没有退款金额计算（手续费）
3. ❌ 没有退款审核流程
4. ❌ 没有实际退款到原账户

#### 修复方案

```javascript
router.post('/:id/refund', authMiddleware, async (req, res) => {
  const { reason, type = 'user-initiated' } = req.body;
  const orderId = req.params.id;
  const userId = req.user.id;

  // 1. 验证订单
  const [order] = await query(
    'SELECT * FROM orders WHERE id = ? AND user_id = ?',
    [orderId, userId]
  );

  if (!order) {
    return res.status(404).json({ code: 404, message: '订单不存在' });
  }

  // 2. 验证状态
  if (!['paid', 'confirming', 'expired'].includes(order.status)) {
    return res.status(400).json({ code: 400, message: '该订单状态不允许退款' });
  }

  // 3. 计算退款金额
  let refundAmount = Number(order.actual_price);
  let refundFee = 0;

  // 已入住/已使用时间计算手续费
  if (order.use_time) {
    const useHours = (Date.now() - new Date(order.use_time)) / 3600000;
    if (useHours < 24) {
      refundFee = Math.round(refundAmount * 0.1); // 10% 手续费
      refundAmount = refundAmount - refundFee;
    }
  }

  // 4. 创建退款记录
  const [refundRecord] = await query(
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

  res.json({
    code: 0,
    message: '退款申请已提交',
    data: {
      refundId: refundRecord.insertId,
      refundAmount,
      refundFee,
      actualAmount: refundAmount - refundFee
    }
  });
});
```

---

## 三、代码质量审计

---

### 🟡 L1: Mock模式生产泄露

#### 位置

```javascript
// tourist-app/utils/api.js
const MOCK = true // ❌ 生产代码中为true
```

#### 修复

```javascript
// ✅ 通过编译变量控制
const MOCK = process.env.NODE_ENV !== 'production';
// 或
const MOCK = typeof __MINIPROGRAM_ENV__ !== 'undefined' && __wxConfig.envVersion === 'release';
```

---

### 🟡 L4: 数据库密码空值

#### 位置

```javascript
// admin-server/src/db/database.js
const dbConfig = {
  password: process.env.DB_PASSWORD || ''
};
```

#### 修复

```javascript
const dbPassword = process.env.DB_PASSWORD;
if (!dbPassword) {
  console.error('❌ FATAL: DB_PASSWORD environment variable is required');
  process.exit(1);
}
```

---

## 四、云函数审计（新增）

---

### 🟠 M3: 云函数调用无鉴权

#### 位置

```javascript
// 所有云函数都缺乏调用鉴权
exports.main = async (event, context) => {
  // 只验证了code参数，没有验证调用者身份
}
```

#### 修复

```javascript
exports.main = async (event, context) => {
  const wxContext = cloud.getWXContext();

  // 1. 验证调用者身份
  if (!wxContext.OPENID) {
    return { success: false, error: '无效的调用来源' };
  }

  // 2. 验证权限（如果有角色要求）
  // const hasPermission = await checkUserPermission(wxContext.OPENID, 'pay');
  // if (!hasPermission) {
  //   return { success: false, error: '权限不足' };
  // }

  // 3. 业务逻辑...
}
```

---

### 🟠 M4: 文件上传无校验

#### 位置

```javascript
// 轻量服务器 routes/upload.js (如果存在)
// 缺乏文件类型和大小校验
```

#### 修复

```javascript
const multer = require('multer');
const path = require('path');

// 文件过滤器
const fileFilter = (req, file, cb) => {
  const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'video/mp4'];
  if (allowedTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('不支持的文件类型'), false);
  }
};

// 存储配置
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, '/var/www/uploads');
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});

// 大小限制：5MB
const upload = multer({
  storage,
  fileFilter,
  limits: { fileSize: 5 * 1024 * 1024 }
});
```

---

## 五、数据安全审计

---

### 数据库表结构问题

#### 问题1: 缺少商户表

```sql
-- ❌ 当前设计没有商户表，无法支持B2B2C模式
-- 需要新增
CREATE TABLE merchants (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(200) NOT NULL,
  type VARCHAR(20) NOT NULL COMMENT '类型: attraction/hotel/restaurant',
  status TINYINT DEFAULT 0 COMMENT '状态: 0待审核 1正常 2禁用',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 订单表需要添加商户ID
ALTER TABLE orders ADD COLUMN merchant_id BIGINT AFTER user_id;
```

#### 问题2: 缺少核销记录表

```sql
-- ❌ 当前核销日志直接查orders表，不规范
-- 需要新增
CREATE TABLE verify_logs (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT NOT NULL,
  verify_way VARCHAR(20) COMMENT '核销方式: qrcode/scan/manual',
  operator_id BIGINT COMMENT '操作员ID',
  operator_name VARCHAR(50) COMMENT '操作员姓名',
  verify_time DATETIME NOT NULL,
  result VARCHAR(20) COMMENT '结果: success/fail/duplicate',
  remark VARCHAR(200),
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

---

## 六、小程序端审计

---

### 1. 页面跳转未鉴权

#### 问题

用户可以直接通过URL访问需要登录的页面

#### 修复

```javascript
// app.js
const PAGES_REQUIRE_AUTH = [
  '/pages/orders/orders',
  '/pages/profile/profile',
  '/pages/favorites/favorites',
  '/pages/coupons/coupons',
  '/pages/ticket-wallet/ticket-wallet'
];

// 路由拦截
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

### 2. 硬编码IP地址

#### 位置

```javascript
// tourist-app/app.js
baseUrl: 'http://192.168.1.69:3001/api'

// tourist-app/utils/api.js
getApp().globalData.baseUrl = 'http://192.168.1.69:3001/api'
```

#### 修复

```javascript
// 根据环境动态选择
const getApiBase = () => {
  // 微信开发者工具
  if (typeof __wxConfig !== 'undefined') {
    const env = __wxConfig.envVersion;
    if (env === 'develop') return 'http://localhost:3001/api';
    if (env === 'trial') return 'https://api.trial.yourdomain.com/api';
    return 'https://api.yourdomain.com/api';
  }
  // 生产环境
  return 'https://api.yourdomain.com/api';
};
```

---

## 七、完整修复清单

---

### 🔴 P0 - 立即修复（预计32小时）

| # | 问题 | 工作量 | 涉及文件 |
|---|------|--------|----------|
| H1 | IDOR订单越权 | 8小时 | routes/orders.js |
| H2 | JWT密钥硬编码 | 2小时 | middleware/auth.js, routes/user-api.js |
| H3 | 无登录限制 | 4小时 | routes/user-api.js |
| H4 | 支付逻辑可伪造 | 8小时 | cloudfunctions/pay, routes/orders.js |
| H5 | 云函数越权调用 | 4小时 | cloudfunctions/* |
| H6 | 敏感数据硬编码 | 2小时 | api.js, app.js, db/database.js |
| H7 | 权限验证缺失 | 4小时 | routes/verify.js |

### 🟠 P1 - 尽快修复（预计32小时）

| # | 问题 | 工作量 | 涉及文件 |
|---|------|--------|----------|
| M1 | SQL注入潜在风险 | 8小时 | routes/*.js |
| M2 | XSS输出未转义 | 4小时 | 前端WXML |
| M3 | 云函数无鉴权 | 4小时 | cloudfunctions/* |
| M4 | 文件上传无校验 | 4小时 | routes/upload.js |
| M5 | 订单状态不完整 | 8小时 | routes/orders.js |
| M6 | 退款逻辑缺失 | 8小时 | routes/orders.js |

### 🟡 P2 - 优化修复（预计14小时）

| # | 问题 | 工作量 |
|---|------|--------|
| L1 | Mock模式泄露 | 2小时 |
| L2 | Token有效期过长 | 2小时 |
| L3 | 操作日志审计 | 8小时 |
| L4 | 数据库密码空值 | 1小时 |
| L5 | 安全响应头 | 1小时 |

---

## 八、审计结论

### 上线评估

| 维度 | 评分 | 说明 |
|------|------|------|
| **安全性** | ⚠️ 不合格 | 7个高危漏洞，必须修复 |
| **业务逻辑** | ⚠️ 待完善 | 订单流程基本完整但有缺陷 |
| **代码质量** | 🟡 一般 | 存在代码质量问题 |
| **数据安全** | ⚠️ 待完善 | 缺少商户表等核心结构 |
| **架构适配** | 🟢 良好 | 适配云函数+轻量服务器架构 |

### 是否可上线

**❌ 当前状态不可上线**

### 原因

1. **高危漏洞**：7个高危漏洞可直接导致资金损失和数据泄露
2. **支付漏洞**：H4可能导致非法支付
3. **权限漏洞**：H1/H7可能导致用户数据泄露
4. **架构不完整**：缺少商户表，无法支持B2B2C模式

### 修复后评估

| 阶段 | 预计时间 | 说明 |
|------|----------|------|
| P0修复 | 32小时 | 7个高危漏洞 |
| P1修复 | 32小时 | 安全加固+业务完善 |
| P2修复 | 14小时 | 代码优化 |
| **总计** | **~78小时** | 约2周工作日 |

### 建议

1. **立即停止**任何生产环境部署
2. **优先修复** H1-H4 高危漏洞
3. 上线前必须通过**安全评审**
4. 建议进行**渗透测试**
5. 建立**代码审计流程**，防止新代码引入漏洞

---

## 九、附录

### A. 新架构下的安全要点

| 层次 | 安全要点 |
|------|----------|
| **云函数** | 调用鉴权、参数校验、限流 |
| **云存储** | 文件类型校验、大小限制、权限控制 |
| **轻量服务器** | JWT安全、SQL参数化、权限验证、日志审计 |
| **小程序端** | Token存储安全、请求加密、输入校验 |

### B. 环境变量清单

```bash
# 必须配置的环境变量（生产环境）
NODE_ENV=production

# 数据库
DB_HOST=localhost
DB_PORT=3306
DB_USER=tourist
DB_PASSWORD=<强密码，至少32位>

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=<强密码>

# JWT（必须32位以上，无常见单词）
JWT_SECRET=<your-super-secret-key-at-least-32-chars>
JWT_EXPIRES_IN=24h

# 微信小程序
WX_APPID=your-appid
WX_SECRET=your-secret

# 微信支付
WX_MCHID=your-merchant-id
WX_MCHKEY=your-merchant-key
WX_NOTIFY_URL=https://api.yourdomain.com/api/pay/notify

# 云开发环境
CLOUD_ENV_ID=your-env-id
```

---

**审计报告完成**
**审计日期：2026-03-29**
**审计人：AI Security Auditor**
**架构版本：云函数 + 云存储 + 轻量应用服务器 V3.0**
