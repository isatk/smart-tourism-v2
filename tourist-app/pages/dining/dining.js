// pages/dining/dining.js
const api = require('../../utils/api.js')

const categoryIcons = {
  0: '🍽️', 1: '🥘', 2: '🍲', 3: '🍖', 4: '🍜', 5: '🏠', 6: '☕'
}

Page({
  data: {
    categories: [
      { id: 0, name: '全部' },
      { id: 1, name: '云南菜' },
      { id: 2, name: '火锅' },
      { id: 3, name: '烧烤' },
      { id: 4, name: '北京菜' }
    ],
    activeCategoryId: 0,
    categoryIcons,
    restaurants: [],
    filteredRestaurants: []
  },

  onLoad() {
    this.loadData()
  },

  async loadData() {
    wx.showLoading({ title: '加载中...' })
    try {
      const restaurants = await api.getRestaurants()
      this.setData({ restaurants, filteredRestaurants: restaurants })
    } catch (e) {
      console.error(e)
    } finally {
      wx.hideLoading()
    }
  },

  onCategoryChange(e) {
    const id = parseInt(e.currentTarget.dataset.id)
    this.setData({ activeCategoryId: id })
    this.applyFilter()
  },

  applyFilter() {
    const { restaurants, activeCategoryId } = this.data
    if (activeCategoryId === 0) {
      this.setData({ filteredRestaurants: restaurants })
    } else {
      this.setData({
        filteredRestaurants: restaurants.filter(r => r.categoryId === activeCategoryId)
      })
    }
  },

  onRestaurantTap(e) {
    const { id } = e.currentTarget.dataset
    wx.navigateTo({ url: `/pages/dining/dining-detail/dining-detail?id=${id}` })
  },

  onOrderTap(e) {
    const { id, name } = e.currentTarget.dataset
    wx.showToast({ title: `点餐: ${name}`, icon: 'none' })
  },

  onPullDownRefresh() {
    this.loadData().finally(() => wx.stopPullDownRefresh())
  }
})
