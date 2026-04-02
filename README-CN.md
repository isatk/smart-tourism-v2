# 智慧旅游综合服务平台 - 部署指南

## 一、项目简介

智慧旅游综合服务平台是一套完整的智慧旅游解决方案，包含微信小程序客户端、Web管理后台和Node.js API服务。

### 1.1 技术架构

| 层级 | 技术 | 说明 |
|------|------|------|
| 前端 | 微信小程序 | 原生开发 |
| 后端 | Node.js + Express | RESTful API |
| 数据库 | MySQL | 关系型数据库 |
| 服务器 | Ubuntu/Nginx | 生产环境 |

### 1.2 服务端口

| 服务 | 端口 | 说明 |
|------|------|------|
| 管理端API | 3000 | 后台接口服务 |
| 用户端API | 3001 | 小程序接口服务 |
| Web后台 | 8080 | 前台静态资源 |

## 二、快速部署

### 2.1 服务器要求

| 配置 | 最低要求 |
|------|----------|
| CPU | 2核 |
| 内存 | 4GB |
| 带宽 | 5Mbps |
| 系统 | Ubuntu 18.04+ |

### 2.2 安装依赖

```bash
# Ubuntu/Debian
apt update && apt upgrade -y
apt install -y nodejs npm mysql nginx

# Node.js 版本 (推荐)
node -v  # >= 16.0
npm -v   # >= 8.0
```

### 2.3 数据库配置

```bash
# 登录MySQL
mysql -uroot -p

# 创建数据库
CREATE DATABASE tourist_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# 创建用户
CREATE USER 'tourist'@'localhost' IDENTIFIED BY 'Tourist2026!@#';
GRANT ALL PRIVILEGES ON tourist_db.* TO 'tourist'@'localhost';
FLUSH PRIVILEGES;

# 导入数据
mysql -utourist -pTourist2026!@# tourist_db < database/init.sql
```

### 2.4 Nginx配置

```nginx
# /etc/nginx/sites-available/tourist

server {
    listen 80;
    server_name 49.234.51.136;

    # 管理端API
    location /api/ {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # 用户端API
    location /user-api/ {
        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # Web后台
    location / {
        root /var/www/tourist-admin/admin-web/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
}
```

### 2.5 PM2启动

```bash
# 全局安装PM2
npm install -g pm2

# 启动管理端API
cd /var/www/tourist-admin/admin-server
pm2 start ecosystem.admin.config.js --name admin-api

# 启动用户端API
pm2 start ecosystem.user.config.js --name user-api

# 保存进程列表
pm2 save

# 设置开机启动
pm2 startup
```

## 三、数据统计

| 数据类型 | 数量 | 状态 |
|----------|------|------|
| 景点 | 40条 | 正常 |
| 酒店 | 33条 | 正常 |
| 餐厅 | 33条 | 正常 |
| 订单 | 145条 | 正常 |
| 用户 | 30条 | 正常 |

## 四、测试验证

### 4.1 API测试

```bash
# 测试管理端登录
curl -X POST http://49.234.51.136/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'

# 测试用户端登录
curl -X POST http://49.234.51.136/api/user/login \
  -H "Content-Type: application/json" \
  -d '{"phone":"13800138001","password":"test123"}'
```

### 4.2 预期响应

```json
{
  "code": 0,
  "message": "登录成功",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

## 五、常见问题

### 5.1 数据库连接失败

**原因：** MySQL服务未启动或密码错误

**解决方案：**
```bash
# 重启MySQL
systemctl restart mysql

# 测试连接
mysql -utourist -pTourist2026!@# tourist_db
```

### 5.2 API接口超时

**原因：** 防火墙未开放端口

**解决方案：**
```bash
# 开放端口
ufw allow 3000/tcp
ufw allow 3001/tcp
ufw allow 80/tcp
ufw allow 443/tcp
```

### 5.3 小程序无法登录

**原因：** users表缺少password字段

**解决方案：**
```sql
ALTER TABLE users ADD COLUMN password VARCHAR(255) AFTER phone;
UPDATE users SET password = '$2a$10$...'; -- bcrypt加密后的密码
```

## 六、维护指南

### 6.1 日志查看

```bash
# PM2日志
pm2 logs admin-api --lines 100

# Nginx日志
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log
```

### 6.2 数据备份

```bash
# 备份数据库
mysqldump -utourist -pTourist2026!@# tourist_db > backup_$(date +%Y%m%d).sql

# 备份代码
tar -czf tourist-admin_$(date +%Y%m%d).tar.gz /var/www/tourist-admin
```

### 6.3 更新部署

```bash
# 拉取最新代码
cd /var/www/tourist-admin
git pull

# 重启服务
pm2 restart all
```

## 七、安全建议

1. 修改MySQL密码为强密码
2. 配置Nginx HTTPS
3. 启用防火墙
4. 定期备份数据
5. 监控日志异常

## 八、技术支持

如有问题，请联系技术支持团队。

---

**版本：** v1.0  
**更新日期：** 2026-04-03
