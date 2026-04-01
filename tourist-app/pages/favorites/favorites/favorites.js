// pages/favorites/favorites.js
const api = require('../../../utils/api.js')

Page({
  data: {
    activeTab: 'attraction', // attraction | hotel | restaurant
    tabs: [
      { key: 'attraction', label: '景点' },
      { key: 'hotel', label: '酒店' },
      { key: 'restaurant', label: '餐厅' }
    ],
    favorites: [],
    loading: false,
    removingId: null // 正在取消收藏的项ID
  },

  onLoad() {
    // 检查登录状态
    if (!wx.getStorageSync('token')) {
      wx.showToast({ title: '请先登录', icon: 'none' })
      setTimeout(() => {
        wx.navigateTo({ url: '/pages/login/login' })
      }, 1500)
      return
    }
    this.loadFavorites()
  },

  onShow() {
    if (wx.getStorageSync('token')) {
      this.loadFavorites()
    }
  },

  onTabChange(e) {
    const tab = e.currentTarget.dataset.tab
    this.setData({ activeTab: tab, favorites: [] })
    this.loadFavorites()
  },

  async loadFavorites() {
    const { activeTab } = this.data
    this.setData({ loading: true })
    wx.showLoading({ title: '加载中...' })
    try {
      const list = await api.getFavorites(activeTab)
      this.setData({ favorites: list || [] })
    } catch (e) {
      console.error('loadFavorites error:', e)
      this.setData({ favorites: [] })
    } finally {
      this.setData({ loading: false })
      wx.hideLoading()
    }
  },

  async onRemoveFavorite(e) {
    const { id } = e.currentTarget.dataset
    const { favorites } = this.data

    wx.showModal({
      title: '确认取消收藏',
      content: '确定要取消收藏该项目吗？',
      confirmText: '取消收藏',
      cancelText: '保留',
      success: async (res) => {
        if (res.confirm) {
          this.setData({ removingId: id })
          wx.showLoading({ title: '取消中...' })
          try {
            await api.removeFavorite(id)
            // 从列表中移除
            const updated = favorites.filter(item => item.id !== id)
            this.setData({ favorites: updated })
            wx.showToast({ title: '已取消收藏', icon: 'success' })
          } catch (e) {
            console.error('removeFavorite error:', e)
            wx.showToast({ title: '取消失败', icon: 'none' })
          } finally {
            this.setData({ removingId: null })
            wx.hideLoading()
          }
        }
      }
    })
  },

  onItemTap(e) {
    const { id, type } = e.currentTarget.dataset
    if (type === 'attraction') {
      wx.navigateTo({ url: `/pages/tickets/tickets?id=${id}` })
    } else if (type === 'hotel') {
      wx.navigateTo({ url: `/pages/hotels/hotel-detail/hotel-detail?id=${id}` })
    } else if (type === 'restaurant') {
      wx.navigateTo({ url: `/pages/dining/dining-detail/dining-detail?id=${id}` })
    }
  }
})
