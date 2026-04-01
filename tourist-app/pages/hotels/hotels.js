// pages/hotels/hotels.js
const api = require('../../utils/api.js')

Page({
  data: {
    hotels: [],
    filteredHotels: [],
    filterIndex: 0,
    filters: ['全部', '经济型', '舒适型', '豪华型'],
    sortIndex: 0,
    sorts: ['推荐排序', '价格升序', '价格降序', '评分最高'],
    searchKeyword: '',
    loading: false
  },

  onLoad() {
    this.loadHotels()
  },

  async loadHotels() {
    this.setData({ loading: true })
    wx.showLoading({ title: '加载中...' })
    try {
      const hotels = await api.getHotels()
      this.setData({ hotels, filteredHotels: hotels })
    } catch (e) {
      console.error(e)
    } finally {
      this.setData({ loading: false })
      wx.hideLoading()
    }
  },

  onSearchInput(e) {
    this.setData({ searchKeyword: e.detail.value })
    this.applyFilters()
  },

  onFilterChange(e) {
    this.setData({ filterIndex: parseInt(e.currentTarget.dataset.index) })
    this.applyFilters()
  },

  onSortChange(e) {
    this.setData({ sortIndex: parseInt(e.currentTarget.dataset.index) })
    this.applyFilters()
  },

  applyFilters() {
    let list = [...this.data.hotels]
    const { filterIndex, sortIndex, searchKeyword } = this.data

    // 搜索过滤
    if (searchKeyword) {
      const kw = searchKeyword.toLowerCase()
      list = list.filter(h => h.name.toLowerCase().includes(kw) || h.location.toLowerCase().includes(kw))
    }

    // 星级/档次过滤
    if (filterIndex === 1) list = list.filter(h => h.star <= 3)
    if (filterIndex === 2) list = list.filter(h => h.star === 4)
    if (filterIndex === 3) list = list.filter(h => h.star === 5)

    // 排序
    if (sortIndex === 1) list.sort((a, b) => a.price - b.price)
    if (sortIndex === 2) list.sort((a, b) => b.price - a.price)
    if (sortIndex === 3) list.sort((a, b) => b.rating - a.rating)

    this.setData({ filteredHotels: list })
  },

  onHotelTap(e) {
    const { id } = e.currentTarget.dataset
    wx.navigateTo({ url: `/pages/hotels/hotel-detail/hotel-detail?id=${id}` })
  },

  onPullDownRefresh() {
    this.loadHotels().finally(() => wx.stopPullDownRefresh())
  }
})
