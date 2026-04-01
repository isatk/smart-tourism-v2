# 智慧旅游小程序 · 微信云开发改造指南

---

## 什么是微信云开发？

微信云开发（Cloud Development）是微信小程序团队提供的一站式后端服务模式，让开发者无需自建服务器，即可使用云端资源。

| 核心能力 | 说明 |
|---------|------|
| **云数据库** | NoSQL JSON 数据库，类似 MongoDB |
| **云存储** | 文件上传/下载/CDN 加速 |
| **云函数** | Node.js 服务端函数，天然鉴权 |
| **云调用** | 免鉴权调用微信开放接口（支付、订阅消息等） |

> 官网：https://developers.weixin.qq.com/miniprogram/dev/wxcloud/

---

## 开通云开发的步骤

### 第一步：开通云开发控制台

1. 打开 [微信公众平台](https://mp.weixin.qq.com/) 登录小程序
2. 进入 **开发 → 开发管理 → 开发设置**，确认 AppID
3. 下载并安装 **微信开发者工具**（最新版本）
4. 在开发者工具中打开小程序项目
5. 点击顶部工具栏 **"云开发"** 按钮 → 同意协议 → 开通

> ⚠️ 开通后会自动创建一个 **云环境**（可创建最多2个），记录好 **环境 ID**（如 `tourist-cloud-1a2b3c`）

### 第二步：配置项目

在 `project.config.json` 中添加：
```json
{
  "cloudfunctionRoot": "./cloudfunctions/",
  "cloud": true
}
```

在 `app.js` 中初始化：
```js
// app.js
App({
  onLaunch() {
    wx.cloud.init({
      env: 'tourist-cloud-1a2b3c', // 你的环境ID
      traceUser: true,
    })
  }
})
```

### 第三步：创建云函数

在 `cloudfunctions/` 目录下创建云函数文件夹 → 右键 → **"上传并部署"**

---

## 云函数 vs 自建后端 对比

| 对比维度 | 云函数 | 自建后端 |
|---------|-------|---------|
| **服务器** | 微信托管，免运维 | 需购买、配置、运维 |
| **成本** | 一定额度内免费，超量付费 | 云服务器 + 数据库 + 带宽 |
| **鉴权** | 微信天然用户身份 | 需自行实现登录/JWT |
| **调用微信接口** | 免鉴权（云调用） | 需后端保存 AppSecret |
| **冷启动** | 有轻微冷启动延迟 | 无（长驻进程） |
| **自定义域** | 受限 | 完全自由 |
| **日志** | 云开发控制台查看 | 自建 ELK / 云日志 |
| **适合规模** | 中小项目、快速迭代 | 大型项目、复杂业务 |

### 结论

- **推荐用云函数**：登录、支付回调、订阅消息推送、景区数据查询等
- **仍需自建后端**：复杂业务逻辑、第三方 API 聚合、需要固定 IP 的场景

---

## 迁移建议

### 阶段一：接入云开发基础层（推荐先做）
```
现有业务                    云开发替代
─────────────────────────────────────────
用户登录 + Token 存储   →   云函数 login() 替代
景区数据 REST API       →   云数据库集合 + 端侧查询
图片存储 OSS/COS        →   云存储
短信发送自建接口        →   云调用或继续用自建
```

### 阶段二：迁移业务逻辑

```js
// 云函数示例：login/index.js
const cloud = require('wx-server-sdk')
cloud.init({ env: cloud.DYNAMIC_CURRENT_ENV })

exports.main = async (event, context) => {
  const { code } = event
  // 通过 code 换取 openid（微信自动完成，无需暴露 AppSecret）
  const res = await cloud.getOpenData({ list: [code] })
  return {
    success: true,
    openid: res.list[0].openid
  }
}
```

### 阶段三：迁移支付

```js
// 云函数：pay/index.js（处理支付回调）
const cloud = require('wx-server-sdk')
cloud.init({ env: cloud.DYNAMIC_CURRENT_ENV })
const db = cloud.database()

exports.main = async (event, context) => {
  // 微信支付回调 body（AES 解密后的明文）
  const { orderId, status, paidAt } = event
  await db.collection('orders').doc(orderId).update({
    data: { status: 'paid', paidAt }
  })
  return { errcode: 0 }
}
```

### 注意事项

1. **环境隔离**：开发/测试/生产建议用3个独立云环境
2. **云函数超时**：默认 20s，可在 `config.json` 中配置 `timeout`
3. **数据库安全规则**：务必配置，不要允许全读写
4. **敏感信息**：AppSecret **不要**放在小程序端，用云调用代替
5. **配额限制**：[官方计费文档](https://developers.weixin.qq.com/miniprogram/dev/wxcloud/billing/quota.html)

---

## 快速检查清单

- [ ] 小程序已开通云开发
- [ ] 获取到环境 ID（格式：`tourist-cloud-xxxx`）
- [ ] `project.config.json` 配置了 `cloudfunctionRoot` 和 `cloud: true`
- [ ] `app.js` 初始化了 `wx.cloud.init()`
- [ ] 云数据库集合已创建
- [ ] 数据库安全规则已配置
- [ ] 至少一个云函数已部署测试
