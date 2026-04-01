/**
 * 微信云开发配置文件
 * 路径：tourist-app/wxcloud/config.js
 *
 * ⚠️ 注意事项：
 * 1. 本文件中的微信 AppID / AppSecret 请勿提交到公开仓库！
 * 2. 生产环境建议使用环境变量或云开发安全配置，不要硬编码。
 */

module.exports = {
  // ==========================================
  // 云开发环境配置
  // ==========================================
  cloudEnv: {
    // 当前使用环境 ID（从微信开发者工具 → 云开发控制台 获取）
    current: 'tourist-cloud-1a2b3c',

    // 环境名称（可选，用于区分多环境）
    envName: {
      development: 'tourist-cloud-dev',
      production:  'tourist-cloud-prod',
    },
  },

  // ==========================================
  // 微信小程序 AppID / AppSecret
  // 用途：云调用接口、UnionID 推送等
  // 存放位置：微信公众平台 → 开发 → 开发管理 → 开发设置
  // ⚠️ AppSecret 仅在后端使用，不要暴露在小程序端
  // ==========================================
  wxMiniProgram: {
    appId: 'wxXXXXXXXXXXXXXXXX',   // 替换为你的 AppID
    appSecret: 'XXXXXXXXXXXXXXXXXXXXXXXX', // 替换为你的 AppSecret（云函数内使用，不在前端暴露）
  },

  // ==========================================
  // 微信支付配置（云调用免鉴权模式）
  // 存放位置：微信支付商家后台 → API 安全
  // ==========================================
  wxPay: {
    mchId: 'XXXXXXXXXXXX',          // 商户号
    subMchId: '',                    // 子商户号（如有）
    apiKey: 'XXXXXXXXXXXXXXXXXXXX', // APIv2 密钥（微信支付商户平台设置）
    // 云函数内使用 wx.cloudPay() 无需传 cert/Key，云调用自动完成 TLS
  },

  // ==========================================
  // 云存储配置
  // ==========================================
  storage: {
    // 上传文件路径前缀规则
    pathRules: {
      avatar:   'avatars/{openid}/',    // 用户头像
      spot:     'spots/{y}/{m}/{d}/',   // 景区图片（按年月分组）
      comment:  'comments/{openid}/',   // 评论图片
      order:    'orders/{y}/{m}/{d}/', // 订单相关文件
    },
    // 允许的文件类型
    allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'pdf'],
    // 单文件大小限制（单位：字节），默认 10MB
    maxFileSize: 10 * 1024 * 1024,
  },

  // ==========================================
  // 云函数全局配置
  // ==========================================
  cloudFunction: {
    // 默认超时时间（毫秒），默认 20000ms
    timeout: 20000,
    // 是否在日志中记录请求参数（生产环境建议关闭）
    logRequest: true,
    // 云函数版本
    version: '1.0.0',
  },

  // ==========================================
  // 第三方短信/推送服务（如需）
  // ==========================================
  sms: {
    enabled: false,
    // 建议使用环境变量注入，不要硬编码
    provider: '', // aliyun / tencent
    secretId:  '',
    secretKey: '',
  },

  // ==========================================
  // 日志等级
  // ==========================================
  logLevel: process.env.NODE_ENV === 'production' ? 'warn' : 'debug',
}
