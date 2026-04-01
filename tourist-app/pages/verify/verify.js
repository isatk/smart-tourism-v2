// pages/verify/verify.js
const api = require('../../utils/api.js')

Page({
  data: {
    // 扫码状态
    scanReady: true,
    // 扫码结果
    verifyCode: '',
    // 订单信息
    orderInfo: null,
    // 核销状态
    verifyStatus: 'idle', // idle | loading | success | error
    verifyResult: null,
    errorMessage: '',
    // 核销员
    operatorName: '',
    // 扫码入口说明
    showTip: true
  },

  onLoad() {
    // 初始化
  },

  onShow() {
    // 检查是否需要恢复扫码
    if (this.data.orderInfo || this.data.verifyStatus === 'success') {
      // 保持当前状态
    }
  },

  // 点击扫码按钮
  onScanTap() {
    if (!this.data.scanReady) return
    wx.scanCode({
      onlyFromCamera: true,
      success: (res) => {
        const code = res.result
        if (!code) {
          wx.showToast({ title: '未识别到二维码', icon: 'none' })
          return
        }
        this.handleVerifyCode(code)
      },
      fail: (err) => {
        if (err.errMsg && err.errMsg.includes('cancel')) return
        wx.showToast({ title: '扫码失败，请重试', icon: 'none' })
      }
    })
  },

  // 手动输入核销码
  onManualInput(e) {
    const code = e.detail.value.trim()
    this.setData({ verifyCode: code })
  },

  // 手动确认核销
  onManualVerify() {
    const code = this.data.verifyCode
    if (!code) {
      wx.showToast({ title: '请输入核销码', icon: 'none' })
      return
    }
    this.handleVerifyCode(code)
  },

  // 处理核销码
  async handleVerifyCode(code) {
    this.setData({ verifyStatus: 'loading', orderInfo: null, errorMessage: '', verifyResult: null, showTip: false })
    wx.showLoading({ title: '验证中...' })

    try {
      // 调用验证接口
      const res = await api.validateVerifyCode(code)

      if (res.code === 0 && res.data.canVerify) {
        // 核销码有效
        this.setData({
          orderInfo: res.data,
          verifyCode: code,
          verifyStatus: 'idle'
        })
      } else if (res.code === 1) {
        // 已核销
        this.setData({
          verifyStatus: 'error',
          errorMessage: '该订单已核销',
          verifyResult: res.data,
          verifyCode: code
        })
      } else {
        // 无效
        this.setData({
          verifyStatus: 'error',
          errorMessage: res.message || '核销码无效',
          verifyCode: code
        })
      }
    } catch (e) {
      this.setData({
        verifyStatus: 'error',
        errorMessage: '验证失败，请重试'
      })
    } finally {
      wx.hideLoading()
    }
  },

  // 执行核销
  async onVerify() {
    const { verifyCode, orderInfo } = this.data
    if (!verifyCode || !orderInfo) return

    // 获取核销员名称（可从本地存储或手动输入）
    const operatorName = wx.getStorageSync('operatorName') || '管理员'

    wx.showModal({
      title: '确认核销',
      content: `确认核销订单：${orderInfo.orderNo}\n商品：${orderInfo.itemName}\n数量：${orderInfo.quantity}？`,
      confirmText: '确认核销',
      confirmColor: '#07C160',
      success: async (modalRes) => {
        if (!modalRes.confirm) return

        wx.showLoading({ title: '核销中...' })
        this.setData({ verifyStatus: 'loading' })

        try {
          const res = await api.executeVerify({ verifyCode, operatorName })

          if (res.code === 0) {
            this.setData({
              verifyStatus: 'success',
              verifyResult: res.data
            })
            // 震动反馈
            wx.vibrateShort({ type: 'success' })
          } else {
            this.setData({
              verifyStatus: 'error',
              errorMessage: res.message || '核销失败'
            })
            wx.vibrateShort({ type: 'error' })
          }
        } catch (e) {
          this.setData({
            verifyStatus: 'error',
            errorMessage: '核销失败，请重试'
          })
        } finally {
          wx.hideLoading()
        }
      }
    })
  },

  // 核销成功 - 继续扫码
  onContinueScan() {
    this.setData({
      verifyStatus: 'idle',
      orderInfo: null,
      verifyCode: '',
      verifyResult: null,
      errorMessage: '',
      showTip: true
    })
  },

  // 核销失败 - 重试
  onRetry() {
    this.setData({
      verifyStatus: 'idle',
      orderInfo: null,
      errorMessage: '',
      showTip: true
    })
  },

  // 保存核销员名称
  onOperatorNameInput(e) {
    const name = e.detail.value
    wx.setStorageSync('operatorName', name)
    this.setData({ operatorName: name })
  },

  onShareAppMessage() {
    return {
      title: '扫码核销',
      path: '/pages/verify/verify'
    }
  }
})
