// pages/profile/profile.js
const api = require('../../utils/api.js')

Page({
  data: {
    userInfo: null,
    userStats: {
      footprint: 0,
      favorites: 0,
      reviews: 0
    },
    coupons: [],
    orders: [],
    orderCounts: {
      pending: 0,
      paid: 0,
      used: 0
    },
    menuItems: [
      { id: 'tickets', icon: '🎫', label: '电子票夹', bgColor: '#E3F2FD', color: '#1A73E8' },
      { id: 'favorites', icon: '❤️', label: '我的收藏', bgColor: '#FFEBEE', color: '#E53935' },
      { id: 'reviews', icon: '✍️', label: '我的点评', bgColor: '#FFF3E0', color: '#FF6D00' },
      { id: 'coupons', icon: '🎟️', label: '优惠券', bgColor: '#E8F5E9', color: '#00A86B' },
      { id: 'feedback', icon: '💬', label: '意见反馈', bgColor: '#F3E5F5', color: '#8E24AA' },
      { id: 'settings', icon: '⚙️', label: '设置', bgColor: '#ECEFF1', color: '#546E7A' },
      { id: 'help', icon: '📞', label: '帮助与客服', bgColor: '#E0F7FA', color: '#00838F' }
    ]
  },

  onLoad() {
    this.loadData()
  },

  onShow() {
    this.loadData()
  },

  async loadData() {
    const token = wx.getStorageSync('token')
    const cachedUserInfo = wx.getStorageSync('userInfo')

    // 未登录显示默认信息
    if (!token) {
      this.setData({
        userInfo: {
          id: 0,
          nickName: '点击登录',
          avatar: 'https://picsum.photos/120/120?random=99',
          level: '未登录',
          levelIcon: ''
        },
        userStats: { footprint: 0, favorites: 0, reviews: 0 },
        coupons: [],
        orders: [],
        orderCounts: { pending: 0, paid: 0, used: 0 }
      })
      return
    }

    wx.showLoading({ title: '加载中...' })
    try {
      // 已登录则请求真实数据
      const [userInfo, userStats, coupons, orders] = await Promise.all([
        api.getUserInfo().catch(() => cachedUserInfo || null),
        api.getUserStats().catch(() => null),
        api.getCoupons().catch(() => []),
        api.getOrders().catch(() => [])
      ])

      // 计算各状态订单数量
      const orderCounts = { pending: 0, paid: 0, used: 0 }
      if (Array.isArray(orders)) {
        orders.forEach(order => {
          if (order.status === 'pending') orderCounts.pending++
          else if (order.status === 'paid') orderCounts.paid++
          else if (order.status === 'used') orderCounts.used++
        })
      }

      // 合并用户信息
      const finalUserInfo = userInfo ? {
        ...userInfo,
        levelIcon: '⭐',
        level: '普通会员'
      } : cachedUserInfo || {
        nickName: '用户',
        avatar: 'https://picsum.photos/120/120?random=99',
        level: '普通会员',
        levelIcon: '⭐'
      }

      // 合并统计数据
      const finalStats = userStats ? {
        footprint: userStats.footprint || 0,
        favorites: userStats.favorites || 0,
        reviews: userStats.reviews || 0
      } : this.data.userStats

      this.setData({
        userInfo: finalUserInfo,
        userStats: finalStats,
        coupons: coupons || [],
        orders: orders || [],
        orderCounts
      })
    } catch (e) {
      console.error('loadData error:', e)
      // 失败时使用缓存
      if (cachedUserInfo) {
        this.setData({ userInfo: cachedUserInfo })
      }
    } finally {
      wx.hideLoading()
    }
  },

  onMenuTap(e) {
    const { id } = e.currentTarget.dataset
    const token = wx.getStorageSync('token')

    // 需要登录的页面
    const requireAuth = ['tickets', 'favorites']
    if (requireAuth.includes(id) && !token) {
      wx.navigateTo({ url: '/pages/login/login' })
      return
    }

    if (id === 'tickets') {
      wx.navigateTo({ url: '/pages/ticket-wallet/ticket-wallet/ticket-wallet' })
    } else if (id === 'favorites') {
      wx.navigateTo({ url: '/pages/favorites/favorites/favorites' })
    } else if (id === 'coupons') {
      wx.navigateTo({ url: '/pages/coupons/coupons/coupons' })
    } else if (id === 'reviews') {
      wx.navigateTo({ url: '/pages/reviews/reviews' })
    } else if (id === 'feedback') {
      wx.showToast({ title: '意见反馈功能开发中', icon: 'none' })
    } else if (id === 'settings') {
      wx.navigateTo({ url: '/pages/settings/settings' })
    } else if (id === 'help') {
      wx.navigateTo({ url: '/pages/help/help' })
    } else {
      wx.showToast({ title: '功能开发中', icon: 'none' })
    }
  },

  onOrderStatusTap(e) {
    const { status } = e.currentTarget.dataset
    const token = wx.getStorageSync('token')
    if (!token) {
      wx.navigateTo({ url: '/pages/login/login' })
      return
    }
    // 跳转到订单列表并筛选对应状态
    wx.navigateTo({ url: '/pages/orders/orders?status=' + status })
  },

  onEditProfile() {
    const token = wx.getStorageSync('token')
    if (!token) {
      wx.navigateTo({ url: '/pages/login/login' })
      return
    }
    wx.navigateTo({ url: '/pages/profile-edit/profile-edit' })
  },

  onPullDownRefresh() {
    this.loadData().finally(() => wx.stopPullDownRefresh())
  },

  // 退出登录
  onLogout() {
    wx.showModal({
      title: '提示',
      content: '确定要退出登录吗？',
      success: (res) => {
        if (res.confirm) {
          wx.removeStorageSync('token')
          wx.removeStorageSync('userInfo')
          this.loadData()
          wx.showToast({ title: '已退出登录', icon: 'success' })
        }
      }
    })
  }
})
