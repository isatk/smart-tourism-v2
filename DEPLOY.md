# 智慧旅游管理后台 - 部署文档

## 📋 目录

- [服务器要求](#服务器要求)
- [快速开始](#快速开始)
- [详细部署步骤](#详细部署步骤)
- [域名配置](#域名配置)
- [HTTPS 配置](#https-配置)
- [备份策略](#备份策略)
- [常见问题](#常见问题)

---

## 🖥️ 服务器要求

### 最低配置

| 配置项 | 要求 |
|--------|------|
| CPU | 2 核 |
| 内存 | 4 GB |
| 硬盘 | 40 GB SSD |
| 带宽 | 2 Mbps |
| 系统 | Ubuntu 20.04+ / Debian 11+ / CentOS 8+ |

### 推荐配置

| 配置项 | 要求 |
|--------|------|
| CPU | 4 核+ |
| 内存 | 8 GB+ |
| 硬盘 | 80 GB+ SSD |
| 带宽 | 5 Mbps+ |
| 系统 | Ubuntu 22.04 LTS |

### 软件依赖

- Docker 20.10+
- Docker Compose v2+
- Nginx（宿主机反向代理，可选）
- Git

---

## 🚀 快速开始

### 一键部署（全新服务器）

```bash
# 下载项目
git clone <repository_url> /var/www/tourist-admin
cd /var/www/tourist-admin

# 一键部署（需要 root 权限）
sudo bash one-click-deploy.sh
```

部署脚本会自动完成：
- [x] 安装 Docker 和 Docker Compose
- [x] 配置 Nginx 反向代理
- [x] 构建并启动所有容器
- [x] 初始化数据库

---

## 📖 详细部署步骤

### 1. 环境准备

#### 1.1 更新系统

```bash
sudo apt update && sudo apt upgrade -y
```

#### 1.2 安装 Docker

```bash
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
# 重新登录使用户组生效
```

#### 1.3 安装 Docker Compose

```bash
sudo apt install docker-compose -y
```

### 2. 配置环境变量

```bash
cd /var/www/tourist-admin
cp .env.example .env
nano .env   # 修改密码和密钥
```

**必填配置项：**

```env
MYSQL_ROOT_PASSWORD=your_secure_password_here
MYSQL_DATABASE=tourist_db
JWT_SECRET=your_jwt_secret_at_least_32_chars
```

### 3. 构建并启动

```bash
# 使用 Docker Compose 启动
docker-compose up -d --build

# 查看容器状态
docker-compose ps

# 查看日志
docker-compose logs -f
```

### 4. 初始化数据库

```bash
# 等待 MySQL 就绪后执行
docker exec -i tourist-mysql mysql -u root -p'your_password' tourist_db < database/schema.sql
```

### 5. 验证部署

```bash
# 检查容器健康状态
docker-compose ps

# 测试 API
curl http://localhost:3000/api/health
curl http://localhost:3001/api/health

# 访问管理后台
# http://your-server-ip
```

---

## 🌐 域名配置

### 步骤 1：域名解析

在域名服务商添加 DNS 记录：

| 记录类型 | 主机记录 | 记录值 |
|----------|----------|--------|
| A | admin | your-server-ip |
| A | api | your-server-ip |
| A | user-api | your-server-ip |

### 步骤 2：配置 Nginx

编辑 `/etc/nginx/sites-available/tourist-admin`：

```nginx
server {
    listen 80;
    server_name admin.yourdomain.com;    # 管理后台域名

    root /var/lib/docker/volumes/tourist_admin-web_static/_data;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

### 步骤 3：重载 Nginx

```bash
sudo nginx -t && sudo systemctl reload nginx
```

---

## 🔒 HTTPS 配置

### 使用 Let's Encrypt（免费）

#### 1. 安装 Certbot

```bash
sudo apt install certbot python3-certbot-nginx -y
```

#### 2. 申请证书

```bash
# 管理后台证书
sudo certbot --nginx -d admin.yourdomain.com

# 同时申请多个域名
sudo certbot --nginx -d admin.yourdomain.com -d api.yourdomain.com
```

#### 3. 自动续期

Let's Encrypt 证书有效期 90 天，Certbot 自动续期：

```bash
# 测试续期
sudo certbot renew --dry-run

# 查看定时任务
sudo systemctl status certbot.timer
```

### 手动配置（已有证书）

编辑 Nginx 配置：

```nginx
server {
    listen 443 ssl http2;
    server_name admin.yourdomain.com;

    ssl_certificate /etc/nginx/ssl/cert.pem;
    ssl_certificate_key /etc/nginx/ssl/key.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    # ... 其他配置同上
}

# HTTP 重定向到 HTTPS
server {
    listen 80;
    server_name admin.yourdomain.com;
    return 301 https://$server_name$request_uri;
}
```

---

## 💾 备份策略

### 自动备份脚本

创建 `/opt/backup-tourist.sh`：

```bash
#!/bin/bash
# ============================================
# 智慧旅游数据库自动备份脚本
# 建议配合 cron 使用：0 2 * * * /opt/backup-tourist.sh
# ============================================

BACKUP_DIR="/opt/backups/tourist"
DATE=$(date +%Y%m%d_%H%M%S)
MYSQL_PWD="your_mysql_password"
DB_NAME="tourist_db"
CONTAINER_NAME="tourist-mysql"

# 创建备份目录
mkdir -p $BACKUP_DIR

# 备份数据库
docker exec $CONTAINER_NAME mysqldump -u root -p"$MYSQL_PWD" \
    --single-transaction --routines --triggers \
    $DB_NAME | gzip > $BACKUP_DIR/db_${DATE}.sql.gz

# 备份上传文件
docker cp $CONTAINER_NAME:/var/lib/mysql $BACKUP_DIR/mysql_${DATE} 2>/dev/null || true

# 保留最近 30 天备份
find $BACKUP_DIR -name "*.gz" -mtime +30 -delete
find $BACKUP_DIR -type d -name "mysql_*" -mtime +30 -exec rm -rf {} + 2>/dev/null || true

# 同步到远程（可选）
# rsync -avz $BACKUP_DIR user@remote-server:/backup/tourist/

echo "[$(date)] 备份完成: db_${DATE}.sql.gz"
```

```bash
# 添加执行权限
sudo chmod +x /opt/backup-tourist.sh

# 添加定时任务（每天凌晨2点）
sudo crontab -e
# 添加：0 2 * * * /opt/backup-tourist.sh >> /var/log/backup-tourist.log 2>&1
```

### 手动备份

```bash
# 备份数据库
docker exec tourist-mysql mysqldump -u root -p'your_password' tourist_db > backup_$(date +%Y%m%d).sql

# 备份整个数据卷
docker run --rm -v tourist_mysql_data:/data -v $(pwd):/backup alpine tar czf /backup/mysql_data.tar.gz -C /data .

# 备份上传文件
tar czf uploads_backup_$(date +%Y%m%d).tar.gz ./admin-server/uploads
```

### 数据恢复

```bash
# 恢复数据库
docker exec -i tourist-mysql mysql -u root -p'your_password' tourist_db < backup_20240101.sql

# 恢复数据卷
docker volume create tourist_mysql_data_new
docker run --rm -v tourist_mysql_data_new:/data -v $(pwd):/backup alpine tar xzf /backup/mysql_data.tar.gz -C /data
```

---

## ❓ 常见问题

### Q1: 容器启动失败，提示端口被占用

```bash
# 查看端口占用
sudo lsof -i :3000
sudo lsof -i :3306

# 杀死占用进程或修改 docker-compose.yml 中的端口映射
```

### Q2: MySQL 连接失败

```bash
# 查看 MySQL 日志
docker-compose logs mysql

# 等待 MySQL 完全就绪（可能需要 60 秒）
docker exec tourist-mysql mysqladmin ping -h localhost -u root -p'password'
```

### Q3: 前端无法访问 API

检查 Nginx 反向代理配置：
```bash
curl http://localhost:3000/api/health   # 确认 API 正常
curl http://localhost/api/health        # 确认 Nginx 代理正常
```

### Q4: 如何更新部署？

```bash
cd /var/www/tourist-admin
git pull
docker-compose pull
docker-compose up -d --build
docker exec -i tourist-mysql mysql -u root -p'password' tourist_db < database/schema.sql
```

### Q5: 如何查看所有容器日志？

```bash
docker-compose logs -f --tail=100
```

### Q6: 防火墙配置

```bash
# Ubuntu/Debian
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable

# 开放 Docker 容器端口（可选）
sudo ufw allow 3000/tcp
sudo ufw allow 3001/tcp
```

---

## 📁 部署文件说明

| 文件 | 说明 |
|------|------|
| `docker-compose.yml` | 容器编排配置（MySQL + API + Web） |
| `.env.example` | 环境变量模板 |
| `nginx.conf` | Nginx 配置模板 |
| `deploy.sh` | 分步骤部署脚本 |
| `one-click-deploy.sh` | 一键部署脚本 |
| `admin-server/Dockerfile` | Admin API 镜像构建 |
| `admin-server/Dockerfile.user` | User API 镜像构建 |
| `admin-web/Dockerfile` | Web 前端镜像构建 |

---

## 🔧 服务架构

```
                        ┌─────────────┐
  用户浏览器 ──────────►│   Nginx     │
                        │   :80/443   │
                        └──────┬──────┘
                               │
              ┌────────────────┼────────────────┐
              │                │                │
              ▼                ▼                ▼
     ┌────────────┐   ┌────────────┐   ┌────────────┐
     │ admin-web   │   │admin-server│   │user-server │
     │  (Nginx)    │   │  (:3000)    │   │  (:3001)   │
     │  静态页面   │   │  管理后台API│   │  用户端API  │
     └────────────┘   └──────┬──────┘   └──────┬──────┘
                             │                  │
                             └────────┬─────────┘
                                      ▼
                             ┌────────────────┐
                             │     MySQL      │
                             │    (:3306)     │
                             └────────────────┘
```
