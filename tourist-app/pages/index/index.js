// pages/index/index.js
const api = require('../../utils/api.js')

Page({
  data: {
    banners: [],
    hotAttractions: [],
    hotHotels: [],
    hotRestaurants: [],
    seasonalRecommend: [],
    searchValue: '',
    currentBanner: 0
  },

  onLoad() {
    this.loadData()
  },

  onShow() {
    // Fix: 从其他页面返回首页时刷新数据
    this.loadData()
  },

  // 下拉刷新
  onPullDownRefresh() {
    this.loadData().finally(() => {
      wx.stopPullDownRefresh()
    })
  },

  async loadData() {
    wx.showLoading({ title: '加载中...' })
    try {
      const [banners, hotAttractions, hotHotels, hotRestaurants, seasonalRecommend] = await Promise.all([
        api.getBanners(),
        api.getHotAttractions(),
        api.getHotels(),
        api.getRestaurants(),
        api.getSeasonalRecommend()
      ])
      this.setData({ banners, hotAttractions, hotHotels, hotRestaurants, seasonalRecommend })
    } catch (e) {
      console.error('loadData error:', e)
    } finally {
      wx.hideLoading()
    }
  },

  // Banner 滑动事件
  onBannerChange(e) {
    this.setData({ currentBanner: e.detail.current })
  },

  // 搜索输入
  onSearchInput(e) {
    this.setData({ searchValue: e.detail.value })
  },

  // 搜索确认
  onSearchConfirm(e) {
    const keyword = e.detail.value || this.data.searchValue
    if (keyword) {
      wx.showToast({ title: `搜索: ${keyword}`, icon: 'none' })
    }
  },

  // 快捷入口点击
  onQuickEntry(e) {
    const { type } = e.currentTarget.dataset
    // tabBar页面需要用switchTab
    const tabRoutes = {
      hotel: '/pages/hotels/hotels',
      food: '/pages/dining/dining'
    }
    const normalRoutes = {
      scenic: '/pages/tickets/tickets',
      tour: '/pages/tickets/tickets'
    }
    if (tabRoutes[type]) {
      wx.switchTab({ url: tabRoutes[type] })
    } else {
      wx.navigateTo({ url: normalRoutes[type] || '/pages/index/index' })
    }
  },

  // 查看更多
  onViewMore(e) {
    const { type } = e.currentTarget.dataset
    const tabRoutes = {
      scenic: '/pages/tickets/tickets'
    }
    if (tabRoutes[type]) {
      wx.switchTab({ url: tabRoutes[type] })
    }
  },

  // 景点卡片点击 - 显示景点详情
  onAttractionTap(e) {
    const { id } = e.currentTarget.dataset
    wx.navigateTo({ url: `/pages/tickets/tickets?id=${id}` })
  },

  // 季节推荐点击
  onSeasonTap(e) {
    const { id } = e.currentTarget.dataset
    wx.navigateTo({ url: `/pages/tickets/tickets?id=${id}` })
  }
})
