# 微信小程序智慧旅游综合服务平台
# 生产环境技术方案

---

**文档信息**

| 属性 | 内容 |
|------|------|
| 项目名称 | 微信小程序智慧旅游综合服务平台 |
| 文档类型 | 技术方案设计 |
| 版本 | V1.0 |
| 创建日期 | 2026-03-29 |

---

## 1. 技术架构总览

### 1.1 系统架构图

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                                    微信小程序                                     │
│                          https://api.weixintour.com                              │
└────────────────────────────────────┬──────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                                   CDN 层 (七牛/阿里云)                            │
│  ┌────────────────────────────────────────────────────────────────────────────┐  │
│  │  - 静态资源加速 (JS/CSS/图片/视频)                                          │  │
│  │  - API 响应加速                                                           │  │
│  │  - HTTPS 证书托管                                                         │  │
│  │  - DDoS 防护                                                              │  │
│  └────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────┬──────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                               负载均衡层 (SLB/Nginx)                            │
│  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐                    │
│  │   Nginx #1     │  │   Nginx #2     │  │   Nginx #3     │                    │
│  │  (主服务器)    │  │  (从服务器)    │  │  (备用)       │                    │
│  └───────┬────────┘  └───────┬────────┘  └───────┬────────┘                    │
└──────────┼──────────────────────┼──────────────────────┼────────────────────────────┘
           │                      │                      │
           ▼                      ▼                      ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                               应用服务层                                          │
│  ┌────────────────────────────────────────────────────────────────────────────┐  │
│  │                           Node.js Cluster 模式                              │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                   │  │
│  │  │  Worker #1   │  │  Worker #2   │  │  Worker #3   │  ...           │  │
│  │  │  (3001端口)  │  │  (3001端口)  │  │  (3001端口)  │                   │  │
│  │  │  用户端API    │  │  用户端API    │  │  用户端API    │                   │  │
│  │  └──────────────┘  └──────────────┘  └──────────────┘                   │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                   │  │
│  │  │  Admin #1   │  │  Admin #2   │  │  Admin #3   │  ...           │  │
│  │  │  (3000端口)  │  │  (3000端口)  │  │  (3000端口)  │                   │  │
│  │  │  管理端API    │  │  管理端API    │  │  管理端API    │                   │  │
│  │  └──────────────┘  └──────────────┘  └──────────────┘                   │  │
│  └────────────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────┬──────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                                数据层                                             │
│  ┌────────────────┐     ┌────────────────┐     ┌────────────────┐            │
│  │   MySQL 主库    │◄───►│  MySQL 从库    │     │   Redis 集群   │            │
│  │   (读写分离)   │     │  (只读)       │     │  (Session+Cache)│            │
│  └───────┬────────┘     └────────────────┘     └───────┬────────┘            │
│          │                                                  │                     │
│          │              ┌────────────────┐              │                     │
│          └──────────────►│   OSS 对象存储   │◄─────────┘                     │
│                           │   (图片/文件)    │                                    │
│                           └────────────────┘                                    │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### 1.2 域名规划

| 域名 | 用途 | 解析 |
|------|------|------|
| weixintour.com | 主域名 | CDN/SLB |
| api.weixintour.com | 用户端API | SLB → API集群 |
| admin-api.weixintour.com | 管理端API | SLB → API集群 |
| admin.weixintour.com | 管理后台 | OSS + CDN |
| static.weixintour.com | 静态资源 | OSS CDN |
| img.weixintour.com | 图片CDN | OSS CDN |

---

## 2. 数据库设计（生产级）

### 2.1 MySQL 主从架构

```sql
-- 主库配置 (my.cnf)
[mysqld]
server-id = 1
log-bin = mysql-bin
binlog-format = ROW
sync-binlog = 1
innodb-flush-log-at-trx-commit = 1
max_connections = 1000
innodb_buffer_pool_size = 2G

-- 从库配置
[mysqld]
server-id = 2
relay-log = mysql-relay
read-only = 1
```

### 2.2 分库分表策略（用户量>100万时）

```
tourist_db
├── users (用户主表)
│   └── 分区: 按 id % 10
├── orders_0 ~ orders_9 (订单表，按月分表)
│   └── 分区: 按 create_time MONTH
└── transactions (交易流水)
    └── 分区: 按 id % 10
```

### 2.3 核心表结构优化

```sql
-- 订单表（带分区）
CREATE TABLE `orders` (
  `id` BIGINT UNSIGNED AUTO_INCREMENT,
  `order_no` VARCHAR(32) NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `merchant_id` BIGINT UNSIGNED,
  `type` ENUM('ticket','hotel','restaurant','mall') NOT NULL,
  `status` ENUM('pending','paid','used','cancelled','refunded') NOT NULL,
  `total_price` DECIMAL(10,2) NOT NULL DEFAULT '0.00',
  `pay_price` DECIMAL(10,2) NOT NULL DEFAULT '0.00',
  `pay_time` DATETIME,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`,`create_time`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB
PARTITION BY RANGE (TO_DAYS(create_time)) (
  PARTITION p202603 VALUES LESS THAN (TO_DAYS('2026-04-01')),
  PARTITION p202604 VALUES LESS THAN (TO_DAYS('2026-05-01')),
  PARTITION p202605 VALUES LESS THAN (TO_DAYS('2026-06-01')),
  PARTITION p_future VALUES LESS THAN MAXVALUE
);

-- 用户表（带索引优化）
CREATE TABLE `users` (
  `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `openid` VARCHAR(64) NOT NULL,
  `unionid` VARCHAR(64),
  `phone` VARCHAR(20) NOT NULL UNIQUE,
  `nickname` VARCHAR(64),
  `avatar` VARCHAR(255),
  `gender` TINYINT DEFAULT 0,
  `level` INT DEFAULT 1,
  `balance` DECIMAL(10,2) DEFAULT '0.00',
  `credit` INT DEFAULT 0,
  `status` TINYINT DEFAULT 1,
  `last_login_time` DATETIME,
  `last_login_ip` VARCHAR(45),
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uk_openid` (`openid`),
  KEY `idx_phone` (`phone`),
  KEY `idx_unionid` (`unionid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

---

## 3. 缓存架构

### 3.1 Redis 集群配置

```
┌─────────────────────────────────────┐
│           Redis Sentinel 集群          │
│  ┌─────────┐                        │
│  │ Master  │ ← 自动故障转移           │
│  │ 6379    │                        │
│  └────┬────┘                        │
│  ┌────┴────┐                        │
│  │ Sentinel │                        │
│  │ Monitor  │                        │
│  └─────────┘                        │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐│
│  │ Slave#1 │ │ Slave#2 │ │ Slave#3 ││
│  │ 6380    │ │ 6381    │ │ 6382    ││
│  └─────────┘ └─────────┘ └─────────┘│
└─────────────────────────────────────┘
```

### 3.2 缓存策略

| 数据类型 | 缓存Key | TTL | 更新策略 |
|----------|---------|-----|----------|
| 首页Banner | `banner:list` | 1小时 | 后台编辑时删除 |
| 热门景点 | `tickets:hot` | 30分钟 | 自动过期 |
| 景点详情 | `ticket:${id}` | 2小时 | 自动过期 |
| 酒店详情 | `hotel:${id}` | 2小时 | 自动过期 |
| 用户Session | `session:${token}` | 7天 | 手动删除 |
| 验证码 | `sms:${phone}` | 5分钟 | 自动过期 |
| 频率限制 | `rate:${ip}` | 1分钟 | 自动过期 |

### 3.3 Redis 配置

```redis
# redis.conf (生产环境)
bind 0.0.0.0
port 6379
requirepass YourRedisPassword

# 内存策略
maxmemory 2gb
maxmemory-policy allkeys-lru

# AOF 持久化
appendonly yes
appendfsync everysec
auto-aof-rewrite-percentage 100
auto-aof-rewrite-min-size 64mb

# 连接池
timeout 0
tcp-keepalive 300
```

---

## 4. API 性能优化

### 4.1 Node.js Cluster 配置

```javascript
// app-user.js (生产环境)
const cluster = require('cluster');
const os = require('os');

const CPU_COUNT = os.cpus().length;

if (cluster.isMaster) {
  // 主进程创建 Worker
  for (let i = 0; i < CPU_COUNT; i++) {
    cluster.fork();
  }

  // 监听 Worker 退出事件
  cluster.on('exit', (worker, code, signal) => {
    console.log(`Worker ${worker.process.pid} died`);
    cluster.fork(); // 自动重启
  });
} else {
  // Worker 进程运行应用
  app.listen(3001, '0.0.0.0');
  console.log(`Worker ${process.pid} started`);
}
```

### 4.2 API 响应压缩

```javascript
const compression = require('compression');
app.use(compression({
  level: 6,
  threshold: 1024,
  filter: (req, res) => {
    if (req.headers['x-no-compression']) return false;
    return compression.filter(req, res);
  }
}));
```

### 4.3 请求限流

```javascript
const rateLimit = require('express-rate-limit');

// API 限流
const apiLimiter = rateLimit({
  windowMs: 60 * 1000, // 1分钟
  max: 100, // 100次请求
  message: { code: 429, message: '请求过于频繁，请稍后再试' },
  standardHeaders: true,
  legacyHeaders: false
});

// 登录限流
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15分钟
  max: 5, // 5次尝试
  message: { code: 429, message: '登录尝试次数过多，请15分钟后再试' }
});

app.use('/api/', apiLimiter);
app.use('/api/user/login', loginLimiter);
```

### 4.4 响应格式优化

```javascript
// 统一响应格式
function apiResponse(res, data = null, message = 'success', code = 0) {
  res.json({
    code,
    message,
    data,
    timestamp: Date.now(),
    // ETag 支持
    'Cache-Control': 'no-cache'
  });
}

// Gzip 压缩
const zlib = require('zlib');
function compressResponse(req, res, data) {
  const acceptEncoding = req.headers['accept-encoding'] || '';
  if (acceptEncoding.includes('gzip')) {
    zlib.gzip(JSON.stringify(data), (err, buffer) => {
      res.set('Content-Encoding', 'gzip');
      res.send(buffer);
    });
  } else {
    res.json(data);
  }
}
```

---

## 5. 安全加固

### 5.1 HTTPS 配置 (Nginx)

```nginx
# /etc/nginx/conf.d/api.weixintour.com.conf

server {
    listen 443 ssl http2;
    server_name api.weixintour.com;

    # SSL 证书
    ssl_certificate /etc/ssl/certs/api.weixintour.com/fullchain.pem;
    ssl_certificate_key /etc/ssl/certs/api.weixintour.com/privkey.pem;

    # SSL 安全配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256;
    ssl_prefer_server_ciphers off;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 1d;

    # HSTS
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;

    # 安全头
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;

    # CORS 配置
    location / {
        # 允许的域名
        add_header 'Access-Control-Allow-Origin' '$http_origin' always;
        add_header 'Access-Control-Allow-Credentials' 'true' always;
        add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS' always;
        add_header 'Access-Control-Allow-Headers' 'DNT,Authorization,Token,Content-Type' always;

        if ($request_method = 'OPTIONS') {
            return 204;
        }

        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 5.2 API 鉴权中间件

```javascript
// auth.js (JWT 验证)
const jwt = require('jsonwebtoken');
const JWT_SECRET = process.env.JWT_SECRET;

function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ code: 401, message: '未授权，请先登录' });
  }

  const token = authHeader.substring(7);

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded; // { id, phone, level }
    next();
  } catch (err) {
    if (err.name === 'TokenExpiredError') {
      return res.status(401).json({ code: 401, message: '登录已过期，请重新登录' });
    }
    return res.status(401).json({ code: 401, message: '无效的Token' });
  }
}

// 权限验证
function requireLevel(level) {
  return (req, res, next) => {
    if (req.user.level < level) {
      return res.status(403).json({ code: 403, message: '权限不足' });
    }
    next();
  };
}

// 敏感操作日志
function logSensitiveOperation(req, res, next) {
  const sensitiveAPIs = ['/orders/create', '/orders/refund', '/user/withdraw'];
  if (sensitiveAPIs.includes(req.path)) {
    console.log(`[SECURITY] ${new Date().toISOString()} ${req.user.phone} ${req.method} ${req.path}`, {
      ip: req.ip,
      body: req.body
    });
  }
  next();
}
```

### 5.3 SQL 注入防护

```javascript
// 使用 mysql2 的预处理
const { query } = require('../db/database');

async function getUserById(id) {
  // 安全：参数化查询
  const [rows] = await query(
    'SELECT id, phone, nickname FROM users WHERE id = ?',
    [id]
  );
  return rows[0];
}

// 避免：字符串拼接
// const sql = `SELECT * FROM users WHERE phone = '${phone}'`; ❌ 危险
```

---

## 6. 日志系统

### 6.1 分级日志

```javascript
// logger.js
const log4js = require('log4js');

log4js.configure({
  appenders: {
    console: { type: 'console' },
    file: { type: 'file', filename: 'logs/app.log' },
    error: { type: 'file', filename: 'logs/error.log' },
    access: { type: 'file', filename: 'logs/access.log' }
  },
  categories: {
    default: { appenders: ['console', 'file'], level: 'info' },
    error: { appenders: ['console', 'error'], level: 'error' },
    access: { appenders: ['access'], level: 'info' }
  }
});

const logger = {
  info: (msg, meta) => log4js.getLogger().info(msg, meta),
  error: (msg, err) => log4js.getLogger('error').error(msg, err),
  access: (req, res, duration) => log4js.getLogger('access').info({
    method: req.method,
    url: req.url,
    status: res.statusCode,
    duration: `${duration}ms`,
    ip: req.ip,
    user: req.user?.phone
  })
};

module.exports = logger;
```

### 6.2 日志收集 (ELK Stack)

```
应用日志 ──┬── Filebeat ───┬── Elasticsearch ─── Kibana
           │               │
           └── Logstash ──┘
```

### 6.3 日志分析规则

| 关键词 | 告警级别 | 处理 |
|--------|----------|------|
| `ERROR` | 高 | 立即处理 |
| `timeout` | 中 | 优化性能 |
| `UNAUTHORIZED` | 低 | 监控趋势 |
| `SQL_ERROR` | 高 | 检查SQL |
| `XSS_ATTACK` | 高 | 安全事件 |

---

## 7. 监控告警

### 7.1 监控指标

| 分类 | 指标 | 阈值 | 告警 |
|------|------|------|------|
| 服务 | CPU使用率 | >80% | 15分钟 |
| 服务 | 内存使用率 | >85% | 15分钟 |
| 服务 | 磁盘使用率 | >90% | 1小时 |
| 服务 | Node.js进程数 | <2 | 5分钟 |
| API | QPS | >500 | 5分钟 |
| API | 响应时间P99 | >2s | 10分钟 |
| API | 错误率 | >1% | 5分钟 |
| 数据库 | 连接数 | >80% | 15分钟 |
| 数据库 | 慢查询数 | >10/分钟 | 15分钟 |
| Redis | 内存使用率 | >70% | 30分钟 |
| Redis | 连接数 | >1000 | 15分钟 |

### 7.2 告警通知

```javascript
// alert.js
const https = require('https');

async function sendAlert(title, message, level) {
  const webhook = process.env.DINGTALK_WEBHOOK;

  const data = {
    msgtype: 'markdown',
    markdown: {
      title,
      text: `### ${title}\n\n${message}\n\n> 级别: ${level}\n> 时间: ${new Date().toISOString()}`
    }
  };

  // 发送到钉钉/飞书/企业微信
  await fetch(webhook, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
  });
}

// 使用示例
process.on('uncaughtException', (err) => {
  logger.error('未捕获异常', err);
  sendAlert('服务异常', `Worker ${process.pid} 发生未捕获异常`, '严重');
  process.exit(1);
});
```

### 7.3 健康检查

```javascript
// /api/health
app.get('/api/health', async (req, res) => {
  const health = {
    status: 'ok',
    uptime: process.uptime(),
    timestamp: Date.now(),
    services: {}
  };

  // 检查 MySQL
  try {
    await query('SELECT 1');
    health.services.mysql = 'ok';
  } catch (e) {
    health.services.mysql = 'error';
    health.status = 'degraded';
  }

  // 检查 Redis
  try {
    await redis.ping();
    health.services.redis = 'ok';
  } catch (e) {
    health.services.redis = 'error';
    health.status = 'degraded';
  }

  const statusCode = health.status === 'ok' ? 200 : 503;
  res.status(statusCode).json(health);
});
```

---

## 8. CI/CD 流程

### 8.1 GitLab CI 配置

```yaml
# .gitlab-ci.yml
stages:
  - test
  - build
  - deploy

variables:
  DOCKER_IMAGE: registry.weixintour.com/tourist-admin
  SERVER_DIR: /var/www/tourist-admin

test:
  stage: test
  image: node:18-alpine
  script:
    - npm ci
    - npm run lint
    - npm test
  only:
    - develop

build:
  stage: build
  image: node:18-alpine
  script:
    - npm ci
    - npm run build
    - docker build -t $DOCKER_IMAGE:$CI_COMMIT_SHA .
    - docker push $DOCKER_IMAGE:$CI_COMMIT_SHA
  only:
    - master
  artifacts:
    paths:
      - dist/

deploy:
  stage: deploy
  script:
    - ssh deploy@server "cd $SERVER_DIR && ./deploy.sh $CI_COMMIT_SHA"
  only:
    - master
```

### 8.2 部署脚本

```bash
#!/bin/bash
# deploy.sh

VERSION=$1
BACKUP_DIR=/var/www/tourist-admin/backups
APP_DIR=/var/www/tourist-admin

echo "=== 开始部署 v$VERSION ==="

# 1. 备份当前版本
cd $APP_DIR
tar -czf $BACKUP_DIR/backup_$(date +%Y%m%d_%H%M%S).tar.gz admin-server admin-web

# 2. 停止服务
pm2 stop all

# 3. 拉取新版本
docker pull registry.weixintour.com/tourist-admin:$VERSION
docker-compose pull
docker-compose up -d

# 4. 健康检查
sleep 10
curl -f http://localhost:3001/api/health || {
  echo "健康检查失败，回滚..."
  pm2 resurrect backup
  exit 1
}

# 5. 重启服务
pm2 restart all

# 6. 清理旧镜像
docker image prune -f

echo "=== 部署完成 v$VERSION ==="
```

---

## 9. 备份策略

### 9.1 备份计划

| 类型 | 频率 | 保留 | 存储 |
|------|------|------|------|
| 全量备份 | 每天凌晨3点 | 7天 | 本地 + OSS |
| 增量备份 | 每小时 | 24小时 | 本地 |
| Binlog备份 | 实时 | 7天 | OSS |
| 配置文件 | 每次部署 | 30天 | Git |

### 9.2 备份脚本

```bash
#!/bin/bash
# backup.sh

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR=/var/www/tourist-admin/backups
OSS_BUCKET=oss://tourist-backups

mkdir -p $BACKUP_DIR

# MySQL 全量备份
mysqldump -hlocalhost -utourist -p'$PASSWORD' \
  --single-transaction \
  --routines \
  --triggers \
  --events \
  tourist_db | gzip > $BACKUP_DIR/tourist_db_$DATE.sql.gz

# 上传到 OSS
ossutil cp $BACKUP_DIR/tourist_db_$DATE.sql.gz $OSS_BUCKET/

# 删除本地超过7天的备份
find $BACKUP_DIR -name "*.sql.gz" -mtime +7 -delete

# 删除 OSS 超过30天的备份
ossutil ls $OSS_BUCKET/ | grep "tourist_db" | head -n -4 | awk '{print $NF}' | xargs -I {} ossutil rm {}

echo "[$DATE] 备份完成"
```

---

## 10. 性能优化参数

### 10.1 Node.js 参数

```bash
# /etc/sysctl.conf

# 文件描述符限制
fs.file-max = 65535

# 网络参数
net.core.somaxconn = 65535
net.ipv4.tcp_fin_timeout = 30
net.ipv4.tcp_keepalive_time = 1200
net.ipv4.tcp_max_syn_backlog = 65535

# 内存映射文件限制
fs.mmap_max_count = 65535
```

```bash
# /etc/security/limits.conf
* soft nofile 65535
* hard nofile 65535
```

```javascript
// PM2 配置 (ecosystem.config.js)
module.exports = {
  apps: [{
    name: 'user-api',
    script: 'src/app-user.js',
    instances: 0, // 自动根据CPU核心数
    exec_mode: 'cluster',
    env_production: {
      NODE_ENV: 'production',
      NODE_OPTIONS: '--max-old-space-size=2048'
    },
    max_memory_restart: '2G',
    error_file: 'logs/error.log',
    out_file: 'logs/out.log',
    log_date_format: 'YYYY-MM-DD HH:mm:ss',
    merge_logs: true
  }]
};
```

### 10.2 Nginx 参数

```nginx
# /etc/nginx/nginx.conf
worker_processes auto;
worker_rlimit_nofile 65535;

events {
    worker_connections 65535;
    multi_accept on;
    use epoll;
}

http {
    # 基础配置
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;

    # Gzip
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_min_length 1024;
    gzip_types text/plain text/css application/json application/javascript;

    # 缓冲区
    client_body_buffer_size 10m;
    proxy_buffer_size 128k;
    proxy_buffers 4 256k;

    # 超时
    proxy_connect_timeout 60s;
    proxy_send_timeout 60s;
    proxy_read_timeout 60s;
}
```

---

## 11. 应急响应

### 11.1 故障分级

| 级别 | 定义 | 响应时间 | 恢复时间 |
|------|------|----------|----------|
| P1 | 全站不可用 | 5分钟 | 30分钟 |
| P2 | 核心功能不可用 | 15分钟 | 1小时 |
| P3 | 非核心功能异常 | 1小时 | 4小时 |
| P4 | 性能下降 | 4小时 | 24小时 |

### 11.2 应急流程

```
故障发生
    │
    ▼
确认故障 (5分钟内)
    │
    ├─── 立即通知 ───► 技术负责人
    │
    ▼
紧急处理
    │
    ├─── 检查日志 ────► PM2 logs / Nginx logs
    │
    ├─── 降级服务 ────► 关闭非核心功能
    │
    └─── 回滚版本 ────► ./rollback.sh
    │
    ▼
恢复服务
    │
    ├─── 功能验证 ────► 测试核心流程
    │
    └─── 通知用户 ────► 公告/群发消息
    │
    ▼
事后分析 (24小时内)
    │
    ├─── 编写报告 ────► 故障报告
    │
    └─── 改进措施 ────► 优化方案
```

---

## 12. 技术选型汇总

| 层级 | 技术 | 说明 |
|------|------|------|
| 小程序 | 微信小程序 | 原生开发 |
| 前端框架 | Vue.js 3 + Element Plus | 管理后台 |
| 后端框架 | Node.js + Express | RESTful API |
| 数据库 | MySQL 8.0 | 主从架构 |
| 缓存 | Redis 6.x | Sentinel集群 |
| 存储 | OSS 对象存储 | 图片/文件 |
| CDN | 阿里云CDN | 静态加速 |
| 负载均衡 | SLB / Nginx | 7层负载 |
| 容器 | Docker + Docker Compose | 开发/部署 |
| 进程管理 | PM2 | Node.js进程 |
| 日志 | ELK Stack | 日志收集 |
| 监控 | Prometheus + Grafana | 指标监控 |
| CI/CD | GitLab CI | 自动化部署 |
| SSL | Let's Encrypt | 免费证书 |

---

**文档结束**
