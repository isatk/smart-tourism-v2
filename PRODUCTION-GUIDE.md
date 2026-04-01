# 微信小程序智慧旅游综合服务平台
# 生产环境部署建议

---

**文档信息**

| 属性 | 内容 |
|------|------|
| 项目名称 | 微信小程序智慧旅游综合服务平台 |
| 版本 | V2.0 |
| 创建日期 | 2026-03-29 |
| 负责人 | Lotus Rina |

---

## 1. 生产环境架构建议

### 1.1 推荐架构拓扑

```
                         ┌─────────────────────────────────────────────────┐
                         │                    用户端 (微信小程序)               │
                         │                    https://yourdomain.com              │
                         └─────────────────────────┬───────────────────────────┘
                                                   │
                         ┌─────────────────────────▼───────────────────────────┐
                         │                    CDN / 域名解析                        │
                         │                    DNS + SSL                          │
                         └─────────────────────────┬───────────────────────────┘
                                                   │
         ┌─────────────────────────────────────────┼─────────────────────────────────────────┐
         │                                         │                                         │
         │              ┌──────────────────────────▼──────────────────────────┐             │
         │              │               Nginx / Caddy 反向代理                  │             │
         │              │         (80 → 443 重定向, SSL证书)                 │             │
         │              │         (负载均衡, 静态资源缓存)                    │             │
         │              └──────┬─────────────────┬─────────────────┬──────┘             │
         │              ┌──────▼──────┐   ┌──────▼──────┐   ┌──────▼──────┐             │
         │              │   管理后台    │   │  用户端API   │   │  管理端API   │             │
         │              │  (Vue.js)   │   │  (Node.js)  │   │  (Node.js)  │             │
         │              │   8080端口   │   │   3001端口   │   │   3000端口   │             │
         │              └─────────────┘   └──────┬───────┘   └──────┬───────┘             │
         │                                         │                    │                   │
         │              ┌─────────────────────────┼────────────────────┘                   │
         │              │                         │                                           │
         │              │              ┌──────────▼──────────┐                               │
         │              │              │        MySQL 主库       │                               │
         │              │              │       (读写分离)        │                               │
         │              │              └──────────┬──────────┘                               │
         │              │                         │                                           │
         │              │              ┌───────────▼───────────┐                               │
         │              │              │        Redis 缓存        │                               │
         │              │              │     (Session + 热点缓存) │                               │
         │              │              └───────────────────────┘                               │
         └─────────────────────────────────────────────────────────────────────────────────────┘
```

### 1.2 服务端口规划

| 服务 | 容器端口 | 宿主机端口 | 域名 | 说明 |
|------|-----------|------------|------|------|
| Nginx | 80 | 80 | yourdomain.com | HTTP重定向到HTTPS |
| Nginx | 443 | 443 | yourdomain.com | HTTPS + SSL证书 |
| 用户端API | 3001 | 3001 | api.yourdomain.com | 小程序接口 |
| 管理端API | 3000 | 3000 | admin-api.yourdomain.com | 后台管理接口 |
| 管理后台 | 80 | 8080 | admin.yourdomain.com | Vue.js静态文件 |
| MySQL | 3306 | 3306 | mysql.yourdomain.com | 数据库 |
| Redis | 6379 | 6379 | redis.yourdomain.com | 缓存 |

---

## 2. 服务器配置建议

### 2.1 最低配置（开发/测试）

| 配置项 | 规格 |
|--------|------|
| CPU | 2核 |
| 内存 | 4GB |
| 硬盘 | 50GB SSD |
| 带宽 | 5Mbps |
| 系统 | Ubuntu 22.04 LTS |

### 2.2 推荐配置（生产环境）

| 配置项 | 规格 | 说明 |
|--------|------|------|
| CPU | 4核 | 应对并发请求 |
| 内存 | 8GB | Node.js + MySQL + Redis |
| 硬盘 | 100GB SSD | 数据 + 日志 + 备份 |
| 带宽 | 10Mbps | 微信小程序响应速度 |
| 系统 | Ubuntu 22.04 LTS | 长期支持，稳定可靠 |

### 2.3 高可用配置（用户量>10000）

| 配置项 | 规格 | 说明 |
|--------|------|------|
| CPU | 8核 × 2台 | 主从 + 负载均衡 |
| 内存 | 16GB × 2台 | 主从架构 |
| 硬盘 | 200GB SSD × 2台 | RAID1 备份 |
| 带宽 | 50Mbps | CDN加速 |
| 数据库 | RDS MySQL 2核4GB | 读写分离，自动备份 |

---

## 3. 环境准备清单

### 3.1 必做准备项

| # | 事项 | 优先级 | 状态 | 说明 |
|---|------|--------|------|------|
| 1 | 服务器购买 + SSH密钥 | P0 | ⬜ | 推荐阿里云/腾讯云 |
| 2 | 域名购买 + ICP备案 | P0 | ⬜ | 小程序必需，已备案域名 |
| 3 | SSL证书申请 | P0 | ⬜ | 推荐 Let's Encrypt 免费证书 |
| 4 | 微信小程序账号 | P0 | ⬜ | AppID + AppSecret |
| 5 | 微信支付商户号 | P0 | ⬜ | 开通Native支付 |
| 6 | 微信公众号 | P1 | ⬜ | 服务号，用于消息推送 |
| 7 | 短信服务 | P1 | ⬜ | 阿里云/腾讯云短信 |
| 8 | 对象存储OSS | P2 | ⬜ | 图片/文件存储 |

### 3.2 域名规划

| 域名 | 用途 | 解析到 |
|------|------|--------|
| yourdomain.com | 官网/小程序入口 | 服务器IP |
| api.yourdomain.com | 用户端API | 服务器IP |
| admin.yourdomain.com | 管理后台 | 服务器IP |
| admin-api.yourdomain.com | 管理端API | 服务器IP |
| static.yourdomain.com | 静态资源CDN | OSS/七牛云 |

---

## 4. 服务器环境搭建

### 4.1 系统初始化

```bash
# 1. 更新系统
sudo apt update && sudo apt upgrade -y

# 2. 安装基础软件
sudo apt install -y curl wget git vim htop net-tools unzip

# 3. 安装 Node.js 18.x
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# 4. 验证安装
node -v  # v18.x.x
npm -v    # 9.x.x

# 5. 安装 PM2 (进程管理)
sudo npm install -g pm2

# 6. 安装 Docker (可选)
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER
```

### 4.2 安装 MySQL 8.0

```bash
# 1. 安装 MySQL
sudo apt install -y mysql-server

# 2. 启动并设置开机启动
sudo systemctl start mysql
sudo systemctl enable mysql

# 3. 安全配置
sudo mysql_secure_installation
# - 设置root密码
# - 删除匿名用户
# - 禁止root远程登录
# - 删除test数据库

# 4. 创建数据库和用户
sudo mysql -u root -p <<EOF
CREATE DATABASE tourist_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'tourist'@'%' IDENTIFIED BY 'YourStrongPassword123!';
GRANT ALL PRIVILEGES ON tourist_db.* TO 'tourist'@'%';
FLUSH PRIVILEGES;
EOF
```

### 4.3 安装 Redis

```bash
# 1. 安装 Redis
sudo apt install -y redis-server

# 2. 配置 Redis
sudo vim /etc/redis/redis.conf
# 修改: bind 0.0.0.0
# 修改: requirepass YourRedisPassword

# 3. 重启服务
sudo systemctl restart redis-server
```

### 4.4 安装 Nginx

```bash
# 1. 安装 Nginx
sudo apt install -y nginx

# 2. 申请 SSL 证书 (使用 Certbot)
sudo apt install -y certbot python3-certbot-nginx

# 3. 申请证书 (需要域名已解析)
sudo certbot --nginx -d yourdomain.com -d api.yourdomain.com -d admin.yourdomain.com

# 4. 自动续期
sudo systemctl enable certbot.timer
```

---

## 5. 项目部署

### 5.1 目录结构

```bash
mkdir -p /var/www/tourist-admin
mkdir -p /var/www/tourist-admin/logs
mkdir -p /var/www/tourist-admin/uploads
mkdir -p /var/www/tourist-admin/ssl

cd /var/www/tourist-admin
```

### 5.2 上传项目

```bash
# 使用 scp 上传
scp -r C:\Users\Administrator\tourist-admin.zip root@your-server-ip:/var/www/

# 或使用 Git
git clone https://your-repo-url/tourist-admin.git /var/www/tourist-admin
```

### 5.3 安装依赖

```bash
cd /var/www/tourist-admin/admin-server
npm install --production

cd /var/www/tourist-admin/admin-web
npm install
npm run build
```

### 5.4 配置环境变量

```bash
# 创建 .env 文件
cat > /var/www/tourist-admin/admin-server/.env <<EOF
NODE_ENV=production
PORT=3000
USER_API_PORT=3001

# 数据库
DB_HOST=localhost
DB_PORT=3306
DB_USER=tourist
DB_PASSWORD=YourStrongPassword123!
DB_NAME=tourist_db

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=YourRedisPassword

# JWT
JWT_SECRET=your-super-secret-jwt-key-change-in-production
JWT_EXPIRES_IN=7d

# 微信小程序
WX_APPID=your-wechat-appid
WX_SECRET=your-wechat-secret

# 微信支付
WX_MCHID=your-merchant-id
WX_MCHKEY=your-merchant-key
WX_NOTIFY_URL=https://api.yourdomain.com/api/orders/wxpay-notify
EOF
```

---

## 6. Nginx 配置

### 6.1 用户端 API (api.yourdomain.com)

```nginx
# /etc/nginx/sites-available/api.yourdomain.com
server {
    listen 80;
    server_name api.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name api.yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/api.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.yourdomain.com/privkey.pem;

    # API代理
    location / {
        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # 静态资源缓存
    location ~* \.(jpg|jpeg|png|gif|ico|css|js|woff|woff2|ttf|svg)$ {
        proxy_pass http://127.0.0.1:3001;
        expires 7d;
        add_header Cache-Control "public, immutable";
    }

    # 日志
    access_log /var/www/tourist-admin/logs/api-access.log;
    error_log /var/www/tourist-admin/logs/api-error.log;
}
```

### 6.2 管理端 API (admin-api.yourdomain.com)

```nginx
server {
    listen 80;
    server_name admin-api.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name admin-api.yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/admin-api.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/admin-api.yourdomain.com/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

### 6.3 管理后台 (admin.yourdomain.com)

```nginx
server {
    listen 80;
    server_name admin.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name admin.yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/admin.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/admin.yourdomain.com/privkey.pem;

    root /var/www/tourist-admin/admin-web/dist;
    index index.html;

    # Vue History 路由
    location / {
        try_files $uri $uri/ /index.html;
    }

    # 静态资源缓存
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|woff|woff2|ttf|svg)$ {
        expires 30d;
        add_header Cache-Control "public, no-transform";
    }

    # API代理
    location /api {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }
}
```

### 6.4 启用配置

```bash
sudo ln -s /etc/nginx/sites-available/api.yourdomain.com /etc/nginx/sites-enabled/
sudo ln -s /etc/nginx/sites-available/admin-api.yourdomain.com /etc/nginx/sites-enabled/
sudo ln -s /etc/nginx/sites-available/admin.yourdomain.com /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

---

## 7. PM2 进程管理

### 7.1 启动服务

```bash
# 启动管理端API
cd /var/www/tourist-admin/admin-server
pm2 start src/app.js --name "admin-api" --env production

# 启动用户端API
pm2 start src/app-user.js --name "user-api" --env production

# 保存进程列表
pm2 save

# 设置开机启动
pm2 startup systemd
```

### 7.2 PM2 命令

```bash
# 查看状态
pm2 status

# 查看日志
pm2 logs admin-api --lines 100

# 重启服务
pm2 restart admin-api
pm2 restart user-api

# 监控
pm2 monit
```

---

## 8. 数据库初始化

### 8.1 导入数据

```bash
# 导入数据库结构
mysql -u tourist -p tourist_db < /var/www/tourist-admin/database/schema.sql

# 导入初始数据
mysql -u tourist -p tourist_db < /var/www/tourist-admin/database/seed.sql
```

### 8.2 数据库备份脚本

```bash
#!/bin/bash
# /var/www/tourist-admin/backup.sh

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR=/var/www/tourist-admin/backups
mkdir -p $BACKUP_DIR

# 备份数据库
mysqldump -u tourist -p'YourPassword' tourist_db | gzip > $BACKUP_DIR/tourist_db_$DATE.sql.gz

# 删除7天前的备份
find $BACKUP_DIR -name "*.sql.gz" -mtime +7 -delete

# 上传到OSS (可选)
# ossutil cp $BACKUP_DIR/tourist_db_$DATE.sql.gz oss://your-bucket/backups/

echo "Backup completed: tourist_db_$DATE.sql.gz"
```

---

## 9. 安全加固

### 9.1 防火墙配置

```bash
# 配置 ufw
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

### 9.2 SSH 安全

```bash
# 编辑 SSH 配置
sudo vim /etc/ssh/sshd_config

# 修改默认端口 (可选)
Port 2222

# 禁止密码登录，使用密钥
PasswordAuthentication no
PubkeyAuthentication yes

# 重启 SSH
sudo systemctl restart sshd
```

### 9.3 定期更新

```bash
# 创建自动更新脚本
sudo crontab -e

# 每天凌晨3点更新系统
0 3 * * * apt update && apt upgrade -y
```

---

## 10. 微信小程序配置

### 10.1 小程序合法域名配置

登录微信公众平台 → 开发管理 → 开发设置 → 服务器域名：

| 域名 | 用途 |
|------|------|
| https://api.yourdomain.com | request 合法域名 |
| wss://api.yourdomain.com | socket 合法域名 |
| https://static.yourdomain.com | downloadFile 合法域名 |
| https://admin.yourdomain.com | webview 合法域名 |

### 10.2 小程序代码配置

```javascript
// 小程序 app.js 或 api.js
const API_BASE = 'https://api.yourdomain.com'

// 请求封装
function request(url, options) {
  return wx.request({
    url: API_BASE + url,
    header: {
      'Content-Type': 'application/json',
      'Authorization': wx.getStorageSync('token') ? `Bearer ${wx.getStorageSync('token')}` : ''
    },
    ...options
  })
}
```

---

## 11. 部署检查清单

| # | 检查项 | 预期结果 |
|---|--------|----------|
| 1 | 服务器 SSH 连接 | 可正常登录 |
| 2 | Node.js 版本 | v18.x.x |
| 3 | MySQL 连接 | 可连接数据库 |
| 4 | Redis 连接 | 可连接缓存 |
| 5 | Nginx 配置 | `nginx -t` 无错误 |
| 6 | SSL 证书 | HTTPS 正常访问 |
| 7 | API 服务 | http://api.yourdomain.com/api/health 返回正常 |
| 8 | 管理后台 | https://admin.yourdomain.com 可访问 |
| 9 | 微信合法域名 | 小程序开发者工具不报错 |
| 10 | 数据库导入 | 数据正常查询 |

---

## 12. 监控与日志

### 12.1 日志位置

| 服务 | 日志路径 |
|------|----------|
| Nginx 访问日志 | `/var/www/tourist-admin/logs/api-access.log` |
| Nginx 错误日志 | `/var/www/tourist-admin/logs/api-error.log` |
| PM2 日志 | `pm2 logs admin-api` / `pm2 logs user-api` |
| MySQL 慢查询 | `/var/log/mysql/mysql-slow.log` |

### 12.2 监控建议

| 监控项 | 工具 | 说明 |
|--------|------|------|
| 服务器状态 | 阿里云云监控 | CPU/内存/磁盘/网络 |
| API 可用性 | UptimeRobot | 定时检测接口 |
| 错误率 | Sentry | 前端错误上报 |
| 日志分析 | ELK Stack | 日志收集分析 |

---

## 13. 紧急回滚方案

### 13.1 回滚步骤

```bash
# 1. 停止服务
pm2 stop all

# 2. 恢复代码
cd /var/www/tourist-admin
git checkout v1.0.0

# 3. 重装依赖
cd admin-server && npm install --production
cd ../admin-web && npm run build

# 4. 恢复数据库
mysql -u tourist -p tourist_db < backups/tourist_db_YYYYMMDD.sql.gz

# 5. 重启服务
pm2 restart all
```

### 13.2 版本标签

```bash
# 发布前打标签
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

---

## 14. 预估成本

### 14.1 阿里云配置（推荐）

| 服务 | 配置 | 月费用(¥) | 年费用(¥) |
|------|------|-----------|-----------|
| ECS 云服务器 | 4核8G 5M | 300 | 3000 |
| RDS MySQL | 2核4G 100G | 200 | 2000 |
| Redis | 2G | 50 | 500 |
| OSS 存储 | 40G | 10 | 100 |
| CDN | 50G流量 | 30 | 300 |
| SSL证书 | 免费 | 0 | 0 |
| 域名 | .com | 60 | 60 |
| **合计** | - | **~650** | **~6000** |

### 14.2 微信相关费用

| 服务 | 费用 |
|------|------|
| 微信小程序认证 | ¥300/年 |
| 微信支付手续费 | 0.6%-1% 交易额 |
| 微信公众号认证 | ¥300/年（可选） |

---

## 15. 实施时间表

| 阶段 | 任务 | 预计时间 |
|------|------|----------|
| 1 | 服务器采购 + 环境搭建 | 1天 |
| 2 | 域名备案 + SSL证书 | 3-7天 |
| 3 | 项目部署 + 配置 | 1天 |
| 4 | 微信小程序配置 | 1天 |
| 5 | 测试 + 调优 | 2天 |
| 6 | 正式上线 | 1天 |
| **总计** | - | **9-15天** |

---

**文档结束**
