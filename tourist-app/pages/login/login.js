// pages/login/login.js
const api = require('../../utils/api.js')

Page({
  data: {
    phone: '',
    password: '',
    agreeTerms: false,
    isLogin: true, // true=登录, false=注册
    loading: false
  },

  onLoad(options) {
    // 如果已登录，直接跳转
    if (wx.getStorageSync('token')) {
      wx.navigateBack()
    }
    // 检查是否有重定向
    if (options.redirect) {
      this.setData({ redirectUrl: decodeURIComponent(options.redirect) })
    }
  },

  // 手机号输入
  onPhoneInput(e) {
    this.setData({ phone: e.detail.value })
  },

  // 密码输入
  onPasswordInput(e) {
    this.setData({ password: e.detail.value })
  },

  // 同意条款
  onAgreeChange(e) {
    this.setData({ agreeTerms: e.detail.value.length > 0 })
  },

  // 切换登录/注册
  toggleMode() {
    this.setData({ isLogin: !this.data.isLogin })
  },

  // 验证手机号
  validatePhone(phone) {
    if (!phone) {
      wx.showToast({ title: '请输入手机号', icon: 'none' })
      return false
    }
    if (!/^1[3-9]\d{9}$/.test(phone)) {
      wx.showToast({ title: '手机号格式不正确', icon: 'none' })
      return false
    }
    return true
  },

  // 验证密码
  validatePassword(password) {
    if (!password) {
      wx.showToast({ title: '请输入密码', icon: 'none' })
      return false
    }
    if (password.length < 6) {
      wx.showToast({ title: '密码至少6位', icon: 'none' })
      return false
    }
    return true
  },

  // 登录
  async handleLogin() {
    const { phone, password } = this.data
    if (!this.validatePhone(phone)) return
    if (!this.validatePassword(password)) return

    this.setData({ loading: true })
    wx.showLoading({ title: '登录中...' })

    try {
      const res = await api.login({ phone, password })
      if (res.data && res.data.token) {
        // 保存token
        wx.setStorageSync('token', res.data.token)
        // 保存用户信息
        if (res.data.user) {
          wx.setStorageSync('userInfo', res.data.user)
        }
        wx.showToast({ title: '登录成功', icon: 'success' })
        // 延迟跳转 - 使用switchTab回到个人中心
        setTimeout(() => {
          wx.hideLoading()
          // 检查redirectUrl
          const redirectUrl = this.data.redirectUrl
          if (redirectUrl) {
            wx.redirectTo({ url: redirectUrl })
          } else {
            // 跳转到个人中心（tabBar页面需要用switchTab）
            wx.switchTab({ url: '/pages/profile/profile' })
          }
        }, 1500)
        return
      }
      // 登录失败
      wx.hideLoading()
      wx.showToast({ title: res.message || '登录失败', icon: 'none' })
    } catch (e) {
      console.error('login error:', e)
      wx.hideLoading()
      wx.showToast({ title: e.message || '网络错误', icon: 'none' })
    } finally {
      this.setData({ loading: false })
    }
  },

  // 注册
  async handleRegister() {
    const { phone, password, agreeTerms } = this.data
    if (!this.validatePhone(phone)) return
    if (!this.validatePassword(password)) return
    if (!agreeTerms) {
      wx.showToast({ title: '请同意用户协议', icon: 'none' })
      return
    }

    this.setData({ loading: true })
    wx.showLoading({ title: '注册中...' })

    try {
      const res = await api.register({ phone, password })
      if (res.data && res.data.token) {
        // 保存token
        wx.setStorageSync('token', res.data.token)
        // 保存用户信息
        if (res.data.user) {
          wx.setStorageSync('userInfo', res.data.user)
        }
        wx.showToast({ title: '注册成功', icon: 'success' })
        // 延迟跳转
        setTimeout(() => {
          wx.hideLoading()
          wx.switchTab({ url: '/pages/profile/profile' })
        }, 1500)
        return
      }
      wx.hideLoading()
      wx.showToast({ title: res.message || '注册失败', icon: 'none' })
    } catch (e) {
      console.error('register error:', e)
      wx.hideLoading()
      wx.showToast({ title: e.message || '注册失败', icon: 'none' })
    } finally {
      this.setData({ loading: false })
    }
  },

  // 微信授权登录
  handleWechatLogin() {
    // 获取微信授权码
    wx.login({
      success: async (res) => {
        if (res.code) {
          wx.showLoading({ title: '授权中...' })
          try {
            // 调用后端微信授权接口
            const result = await api.request.post('/user/wechat-login', { code: res.code })
            if (result.data && result.data.token) {
              wx.setStorageSync('token', result.data.token)
              wx.showToast({ title: '登录成功', icon: 'success' })
              setTimeout(() => wx.navigateBack(), 1500)
            }
          } catch (e) {
            console.error('wechat login error:', e)
            wx.showToast({ title: '微信授权失败', icon: 'none' })
          } finally {
            wx.hideLoading()
          }
        }
      },
      fail: () => {
        wx.showToast({ title: '微信授权失败', icon: 'none' })
      }
    })
  }
})
