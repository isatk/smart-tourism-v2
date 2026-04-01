// pages/coupons/coupons.js
const api = require('../../../utils/api.js')

const STATUS_TABS = ['全部', '未使用', '已使用', '已过期']

Page({
  data: {
    tabs: STATUS_TABS,
    activeTab: 0,
    coupons: [],
    filteredCoupons: [],
    loading: false,
    emptyText: '暂无优惠券'
  },

  onLoad() {
    this.loadCoupons()
  },

  onShow() {
    if (wx.getStorageSync('token')) {
      this.loadCoupons()
    }
  },

  async loadCoupons() {
    this.setData({ loading: true })
    wx.showLoading({ title: '加载中...' })
    try {
      const coupons = await api.getCoupons()
      // 标准化：补充 status 字段
      // API返回 available: true 表示未使用
      const normalized = (coupons || []).map(c => {
        let status = 'unused' // 默认未使用
        if (c.status === 'used') {
          status = 'used'
        } else if (c.status === 'expired') {
          status = 'expired'
        } else if (c.available === false) {
          status = 'used'
        }
        return {
          ...c,
          status,
          statusText: this.getStatusText(status)
        }
      })
      this.setData({ coupons: normalized })
      this.applyFilter()
    } catch (e) {
      console.error('loadCoupons error:', e)
      this.setData({ coupons: [], filteredCoupons: [] })
    } finally {
      this.setData({ loading: false })
      wx.hideLoading()
    }
  },

  onTabChange(e) {
    const index = parseInt(e.currentTarget.dataset.index)
    this.setData({ activeTab: index })
    this.applyFilter()
  },

  applyFilter() {
    const { coupons, activeTab } = this.data
    const tabName = STATUS_TABS[activeTab]
    if (tabName === '全部') {
      this.setData({ filteredCoupons: coupons })
    } else {
      const statusMap = { '未使用': 'unused', '已使用': 'used', '已过期': 'expired' }
      this.setData({ filteredCoupons: coupons.filter(c => c.status === statusMap[tabName]) })
    }
  },

  async onClaimTap(e) {
    const { id } = e.currentTarget.dataset
    wx.showLoading({ title: '领取中...' })
    try {
      // 优先调用真实领取接口
      if (api.claimCoupon) {
        await api.claimCoupon(id)
      } else {
        // Mock：直接在本地标记为已领取
        const { coupons } = this.data
        const updated = coupons.map(c => {
          if (c.id === id) {
            return { ...c, used: true, status: 'used', statusText: '已使用' }
          }
          return c
        })
        this.setData({ coupons: updated })
        this.applyFilter()
      }
      wx.hideLoading()
      wx.showToast({ title: '领取成功', icon: 'success' })
    } catch (e) {
      wx.hideLoading()
      wx.showToast({ title: '领取失败', icon: 'none' })
    }
  },

  onCouponTap(e) {
    const { id } = e.currentTarget.dataset
    wx.showToast({ title: `优惠券ID: ${id}`, icon: 'none' })
  },

  getStatusText(status) {
    const map = { unused: '未使用', used: '已使用', expired: '已过期' }
    return map[status] || status
  },

  getStatusClass(status) {
    const map = { unused: 'status-unused', used: 'status-used', expired: 'status-expired' }
    return map[status] || ''
  },

  getCouponTypeClass(coupon) {
    // 根据优惠类型返回不同颜色样式
    if (coupon.type === 'hotel') return 'type-hotel'
    if (coupon.type === 'ticket') return 'type-ticket'
    if (coupon.type === 'dining') return 'type-dining'
    return ''
  },

  formatExpireDate(dateStr) {
    if (!dateStr) return ''
    const d = new Date(dateStr)
    return `${d.getFullYear()}.${String(d.getMonth()+1).padStart(2,'0')}.${String(d.getDate()).padStart(2,'0')}`
  },

  noop() {},

  goExplore() {
    wx.switchTab({ url: '/pages/index/index' })
  },

  onPullDownRefresh() {
    this.loadCoupons().finally(() => wx.stopPullDownRefresh())
  }
})
