App({
  globalData: {
    userInfo: null,
    baseUrl: 'http://192.168.1.69:3001/api',
    token: ''
  },
  onLaunch() {
    // 模拟登录
    this.checkLoginStatus()
  },
  checkLoginStatus() {
    const token = wx.getStorageSync('token')
    if (token) {
      this.globalData.token = token
    }
  },
  login(callback) {
    // 模拟登录
    wx.login({
      success: (res) => {
        if (res.code) {
          // 模拟获取 token
          const mockToken = 'mock_token_' + res.code
          wx.setStorageSync('token', mockToken)
          this.globalData.token = mockToken
          callback && callback({ success: true })
        }
      }
    })
  }
})
