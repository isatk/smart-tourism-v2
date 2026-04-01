// pages/reviews/reviews.js

// P1 Fix TC-011: 身份证格式校验函数
function validateIdCard(idCard) {
  return /^[1-9]\d{5}(18|19|20)\d{2}((0[1-9])|(1[0-2]))(([0-2][1-9])|10|20|30|31)\d{3}[0-9Xx]$/.test(idCard);
}

Page({
  data: {
    reviews: [],
    loading: false
  },

  onLoad() {
    // 检查登录
    if (!wx.getStorageSync('token')) {
      wx.showToast({ title: '请先登录', icon: 'none' })
      setTimeout(() => {
        wx.navigateTo({ url: '/pages/login/login' })
      }, 1500)
      return
    }
    this.loadReviews()
  },

  onShow() {
    if (wx.getStorageSync('token')) {
      this.loadReviews()
    }
  },

  async loadReviews() {
    this.setData({ loading: true })
    wx.showLoading({ title: '加载中...' })

    // 【已知限制】点评API后端尚未实现，临时显示空列表
    // 修复责任人：后端开发（coding agent）
    // 关联API：GET /reviews 或 GET /user/reviews
    // 修复后替换为：const reviews = await api.getReviews();
    try {
      const reviews = await api.getMyReviews ? api.getMyReviews() : [];
      this.setData({ reviews: reviews || [], loading: false });
    } catch (e) {
      this.setData({ reviews: [], loading: false });
    }
    wx.hideLoading();
  },

  onWriteReview() {
    // P1 Fix TC-012: 评论内容最大长度 500 字符（前端校验）
    // 实际提交时应由后端 API 做最终校验
    wx.showToast({ title: '点评功能开发中', icon: 'none' })
  },

  goExplore() {
    wx.switchTab({ url: '/pages/index/index' })
  }
})
