# 微信小程序智慧旅游综合服务平台
# 生产环境部署方案（云函数+云存储+轻量服务器）

---

**文档信息**

| 属性 | 内容 |
|------|------|
| 项目名称 | 微信小程序智慧旅游综合服务平台 |
| 方案类型 | 云函数 + 云存储 + 轻量应用服务器 |
| 版本 | V3.0 |
| 创建日期 | 2026-03-29 |

---

## 1. 整体架构设计

### 1.1 架构总览

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              微信小程序 (前端入口)                                │
└────────────────────────────────────┬────────────────────────────────────────────┘
                                     │
                    ┌────────────────┴────────────────┐
                    │      微信云开发 (CloudBase)        │
                    │  ┌──────────────────────────────┐  │
                    │  │   云函数 (SCF)              │  │
                    │  │   - 微信登录/支付           │  │
                    │  │   - 轻量接口/鉴权           │  │
                    │  │   - 云存储文件校验          │  │
                    │  └──────────────────────────────┘  │
                    │  ┌──────────────────────────────┐  │
                    │  │   云数据库 (基础班/专业版)    │  │
                    │  │   - 临时数据缓存             │  │
                    │  │   - 高频访问数据             │  │
                    │  └──────────────────────────────┘  │
                    │  ┌──────────────────────────────┐  │
                    │  │   云存储 (CDN加速)          │  │
                    │  │   - 用户头像/图片/视频       │  │
                    │  │   - 静态资源                 │  │
                    │  └──────────────────────────────┘  │
                    └────────────────────┬─────────────┘
                                         │ HTTPS
                    ┌────────────────────┴─────────────┐
                    │      轻量应用服务器 (Lighthouse)  │
                    │   ┌────────────────────────────┐  │
                    │   │    Node.js 后端服务         │  │
                    │   │    - 管理端API (3000)       │  │
                    │   │    - 用户端API (3001)       │  │
                    │   └────────────────────────────┘  │
                    │   ┌────────────────────────────┐  │
                    │   │    MySQL 数据库             │  │
                    │   │    - 用户信息               │  │
                    │   │    - 订单数据               │  │
                    │   │    - 业务配置               │  │
                    │   └────────────────────────────┘  │
                    │   ┌────────────────────────────┐  │
                    │   │    Redis 缓存              │  │
                    │   │    - Session               │  │
                    │   │    - 热点数据              │  │
                    │   └────────────────────────────┘  │
                    └──────────────────────────────────┘
```

### 1.2 数据流向

| 场景 | 数据流向 |
|------|----------|
| **用户登录** | 小程序 → 云函数(微信登录) → 轻量服务器(创建用户) → 小程序(Token) |
| **文件上传** | 小程序 → 云存储(直传) → 云函数(校验) → 轻量服务器(存地址) |
| **简单查询** | 小程序 → 云函数 → 云数据库 → 小程序 |
| **复杂业务** | 小程序 → 云函数(鉴权) → 轻量服务器(业务逻辑) → 小程序 |
| **微信支付** | 小程序 → 云函数(发起) → 轻量服务器(支付回调) → 小程序 |

---

## 2. 职责划分

### 2.1 云函数（负责"轻、快、微信相关"）

| 职责 | 说明 |
|------|------|
| 微信登录 | 获取openid、unionid |
| 微信支付 | 发起支付、处理回调 |
| 接口鉴权 | Token生成与校验 |
| 轻量接口 | 列表查询、表单提交、验证码 |
| 文件校验 | 云存储文件合法性检查 |
| 定时任务 | 数据统计、缓存清理 |

### 2.2 云存储（负责"文件，省带宽"）

| 资源类型 | 说明 |
|----------|------|
| 用户头像 | 用户上传的头像 |
| banner图片 | 轮播图等静态资源 |
| 业务图片 | 景点/酒店/餐厅图片 |
| 用户上传 | 评论图片、附件 |

**优势：自带CDN加速，不占用轻量服务器带宽**

### 2.3 轻量应用服务器（负责"重、复杂、自主可控"）

| 职责 | 说明 |
|------|------|
| 管理端API | 后台管理所有接口 |
| 复杂业务 | 报表生成、数据统计 |
| 数据库 | MySQL核心业务数据 |
| 第三方对接 | 微信支付、高德地图等 |

---

## 3. 云服务配置

### 3.1 微信云开发配置

```javascript
// 小程序中初始化云开发
// miniprogram/app.js
App({
  onLaunch: function() {
    wx.cloud.init({
      env: 'your-env-id',  // 云开发环境ID
      traceUser: true
    })
  }
})

// 调用云函数
wx.cloud.callFunction({
  name: 'login',  // 登录云函数
  data: { code: res.code }
}).then(res => {
  console.log(res.result.openid)
})
```

### 3.2 云函数目录结构

```
cloudfunctions/
├── login/              # 微信登录
│   ├── index.js
│   └── package.json
├── getPhoneNumber/     # 获取手机号
│   ├── index.js
│   └── package.json
├── pay/               # 支付发起
│   ├── index.js
│   └── package.json
├── payNotify/         # 支付回调
│   ├── index.js
│   └── package.json
├── uploadFile/        # 文件校验
│   ├── index.js
│   └── package.json
├── queryList/         # 列表查询
│   ├── index.js
│   └── package.json
├── submitForm/        # 表单提交
│   ├── index.js
│   └── package.json
└── sendMessage/       # 模板消息
    ├── index.js
    └── package.json
```

### 3.3 云数据库集合

| 集合名 | 用途 |
|--------|------|
| `banners` | 轮播图缓存 |
| `sessions` | 用户会话缓存 |
| `verify_codes` | 验证码缓存 |
| `temp_data` | 临时数据 |

---

## 4. 轻量服务器配置

### 4.1 服务器规格

| 配置项 | 推荐配置 | 说明 |
|--------|----------|------|
| CPU | 2核 | 够用 |
| 内存 | 2GB | 基础版 |
| 带宽 | 5Mbps | 峰值够用 |
| 流量 | 1000GB/月 | 轻度使用 |
| 系统盘 | 40GB SSD | 够用 |
| 价格 | **32元/月** | 年付384元 |

### 4.2 端口分配

| 服务 | 端口 | 说明 |
|------|------|------|
| Nginx | 80/443 | HTTP/HTTPS |
| 用户端API | 3001 | 小程序接口 |
| 管理端API | 3000 | 后台管理接口 |
| SSH | 22 | 服务器管理 |

### 4.3 环境变量配置

```bash
# /etc/environment

# Node.js
NODE_ENV=production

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

# JWT (必须强密钥)
JWT_SECRET=your-super-secret-key-at-least-32-chars
JWT_EXPIRES_IN=7d

# 微信小程序
WX_APPID=your-wechat-appid
WX_SECRET=your-wechat-secret

# 微信支付
WX_MCHID=your-merchant-id
WX_MCHKEY=your-merchant-key
WX_NOTIFY_URL=https://api.yourdomain.com/api/pay/notify

# 云开发
CLOUD_ENV_ID=your-env-id
CLOUD_API_KEY=your-cloud-api-key
```

---

## 5. Nginx 配置

### 5.1 用户端API代理

```nginx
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

    location / {
        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 5.2 管理端API代理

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
    }
}
```

### 5.3 管理后台静态文件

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

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }
}
```

---

## 6. 小程序配置

### 6.1 app.js 配置

```javascript
// miniprogram/app.js
App({
  globalData: {
    // 根据环境切换API地址
    apiBase: 'https://api.yourdomain.com/api',
    // 云开发环境
    cloudEnv: 'your-env-id'
  },

  onLaunch() {
    // 初始化云开发
    wx.cloud.init({
      env: this.globalData.cloudEnv,
      traceUser: true
    })

    // 检查登录状态
    this.checkLogin()
  },

  checkLogin() {
    const token = wx.getStorageSync('token')
    if (token) {
      this.globalData.token = token
    }
  }
})
```

### 6.2 云函数调用封装

```javascript
// miniprogram/utils/cloud.js

/**
 * 调用云函数
 * @param {string} name 云函数名
 * @param {object} data 参数
 */
function callCloud(name, data = {}) {
  return wx.cloud.callFunction({
    name,
    data
  }).then(res => {
    if (res.errMsg.includes('ok')) {
      return res.result
    }
    throw new Error(res.errMsg)
  })
}

/**
 * 调用轻量服务器API
 * @param {string} path 路径
 * @param {string} method 方法
 * @param {object} data 数据
 */
async function callAPI(path, method = 'GET', data = {}) {
  const app = getApp()
  const header = {}

  if (app.globalData.token) {
    header['Authorization'] = `Bearer ${app.globalData.token}`
  }

  return wx.request({
    url: `${app.globalData.apiBase}${path}`,
    method,
    data,
    header
  }).then(res => {
    if (res.statusCode === 200) {
      return res.data
    }
    if (res.statusCode === 401) {
      wx.redirectTo({ url: '/pages/login/login' })
      throw new Error('未登录')
    }
    throw new Error(res.data.message || '请求失败')
  })
}

module.exports = { callCloud, callAPI }
```

### 6.3 小程序合法域名配置

登录微信公众平台 → 开发管理 → 开发设置 → 服务器域名：

| 域名 | 类型 | 用途 |
|------|------|------|
| `api.yourdomain.com` | request合法域名 | API请求 |
| `https://api.yourdomain.com` | request合法域名 | HTTPS |
| `tcb.cloud.tencent.com` | request合法域名 | 云函数 |
| `tcb.cloud.tencent.com` | uploadFile合法域名 | 文件上传 |
| `cos.ap-guangzhou.myqcloud.com` | downloadFile合法域名 | 文件下载 |

---

## 7. 部署流程

### 7.1 第一步：开通微信云开发（5分钟）

1. 打开微信开发者工具，新建项目勾选"云开发"
2. 进入云开发控制台 → 环境设置 → 记录环境ID
3. 创建集合：`banners`, `sessions`, `verify_codes`, `temp_data`

### 7.2 第二步：上传云函数（10分钟）

```bash
# 1. 安装腾讯云CLI
npm install -g @cloudbase/cli

# 2. 登录
tcb login

# 3. 初始化云函数目录
tcb fn init --name login

# 4. 编写云函数代码
# cloudfunctions/login/index.js

# 5. 上传云函数
tcb fn deploy login
```

### 7.3 第三步：部署轻量服务器（15分钟）

```bash
# 1. SSH连接服务器
ssh root@your-server-ip

# 2. 安装Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt install -y nodejs

# 3. 安装Nginx和MySQL
apt install -y nginx mysql-server redis-server

# 4. 创建项目目录
mkdir -p /var/www/tourist-admin
cd /var/www/tourist-admin

# 5. 上传代码（使用git/scp）
git clone https://your-repo.git .

# 6. 安装依赖
cd admin-server && npm install --production

# 7. 配置环境变量
cp .env.example .env
vim .env  # 填写配置

# 8. 初始化数据库
mysql -u root -p < ../database/schema.sql
mysql -u root -p tourist_db < ../database/seed.sql

# 9. 构建管理后台
cd ../admin-web && npm install && npm run build

# 10. 配置Nginx
ln -s /etc/nginx/sites-available/api.yourdomain.com /etc/nginx/sites-enabled/

# 11. 申请SSL证书
certbot --nginx -d api.yourdomain.com -d admin.yourdomain.com

# 12. 启动服务
pm2 start ecosystem.config.js
pm2 startup systemd
```

### 7.4 第四步：小程序配置（5分钟）

1. 填写`app.js`中的API地址和环境ID
2. 配置`project.config.json`中的云开发环境ID
3. 在微信公众平台配置服务器合法域名

---

## 8. 成本清单（年付）

| 服务 | 配置 | 价格 | 说明 |
|------|------|------|------|
| 轻量应用服务器 | 2核2G/5M/40G SSD | **384元/年** | 阿里云/腾讯云新客 |
| 微信云开发 | 个人版 | **118元/年** | 含100万次调用 |
| 域名 | .cn | **60元/年** | 可选 |
| SSL证书 | Let's Encrypt | **免费** | 自动续期 |
| **合计** | - | **~500元/年** | 性价比最高 |

---

## 9. 架构优势

| 对比项 | 纯服务器方案 | 云函数+云存储+轻量服务器 |
|--------|--------------|--------------------------|
| 成本 | 800-1500元/年 | **~500元/年** |
| 运维难度 | 高（需管服务器） | **低（云服务免运维）** |
| 微信登录 | 需手动实现 | **原生支持** |
| 文件存储 | 需自建OSS | **自带CDN** |
| 扩展性 | 一般 | **自动扩缩容** |
| 备案 | 必须 | **云开发可免** |

---

## 10. 安全配置（必做）

### 10.1 JWT密钥安全

```javascript
// 严禁硬编码，必须从环境变量读取
const JWT_SECRET = process.env.JWT_SECRET
if (!JWT_SECRET || JWT_SECRET.length < 32) {
  console.error('FATAL: JWT_SECRET must be at least 32 characters')
  process.exit(1)
}
```

### 10.2 数据库安全

```bash
# MySQL安全配置
mysql_secure_installation
# - 设置root密码
# - 删除匿名用户
# - 禁止root远程登录
# - 删除test数据库
```

### 10.3 防火墙配置

```bash
# 只开放必要端口
ufw default deny incoming
ufw allow 22   # SSH
ufw allow 80   # HTTP
ufw allow 443  # HTTPS
ufw enable
```

---

## 11. 部署检查清单

| # | 检查项 | 状态 |
|---|--------|------|
| 1 | 微信云开发环境开通 | ⬜ |
| 2 | 云函数上传完成 | ⬜ |
| 3 | 轻量服务器购买 | ⬜ |
| 4 | SSH密钥配置 | ⬜ |
| 5 | Node.js/MySQL/Redis安装 | ⬜ |
| 6 | SSL证书申请 | ⬜ |
| 7 | Nginx配置完成 | ⬜ |
| 8 | 数据库初始化 | ⬜ |
| 9 | PM2进程守护配置 | ⬜ |
| 10 | 小程序合法域名配置 | ⬜ |
| 11 | 接口测试通过 | ⬜ |
| 12 | 安全漏洞修复 | ⬜ |

---

## 12. 故障排查

| 问题 | 解决方案 |
|------|----------|
| 云函数调用失败 | 检查环境ID是否正确 |
| API请求超时 | 检查服务器带宽/内存 |
| 数据库连接失败 | 检查密码/权限配置 |
| SSL证书无效 | 重新申请certbot |
| 云存储上传失败 | 检查域名配置 |

---

**文档结束**
