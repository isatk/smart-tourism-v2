// pages/orders/orders.js
const api = require('../../utils/api.js')

// 订单状态: pending(待支付), paid(已支付/待出行), used(已完成/已核销), cancelled(已取消)
const STATUS_TABS = [
  { name: '全部', status: '', count: 0 },
  { name: '待支付', status: 'pending', count: 0 },
  { name: '待出行', status: 'paid', count: 0 },
  { name: '已完成', status: 'used', count: 0 }
]

Page({
  data: {
    tabs: STATUS_TABS.map(t => ({...t})),
    activeTab: 0,
    orders: [],
    filteredOrders: [],
    loading: true,
    typeMap: {
      'attraction': { label: '景点门票', icon: '🏔️', class: 'type-attraction' },
      'ticket': { label: '景点门票', icon: '🏔️', class: 'type-attraction' },
      'hotel': { label: '酒店预订', icon: '🏨', class: 'type-hotel' },
      'restaurant': { label: '餐饮消费', icon: '🍜', class: 'type-restaurant' }
    },
    statusMap: {
      'pending': { text: '待支付', class: 'status-pending' },
      'paid': { text: '待出行', class: 'status-paid' },
      'used': { text: '已完成', class: 'status-used' },
      'cancelled': { text: '已取消', class: 'status-cancelled' }
    }
  },

  onLoad(options) {
    // 根据传入的status设置默认Tab
    if (options && options.status) {
      const statusIndex = STATUS_TABS.findIndex(tab => tab.status === options.status)
      if (statusIndex >= 0) {
        this.setData({ activeTab: statusIndex })
      }
    }
  },

  onShow() {
    // 检查登录状态
    if (!wx.getStorageSync('token')) {
      wx.showToast({ title: '请先登录', icon: 'none' })
      setTimeout(() => {
        wx.navigateTo({ url: '/pages/login/login' })
      }, 1500)
      return
    }
    this.loadOrders()
  },

  onPullDownRefresh() {
    this.loadOrders().finally(() => wx.stopPullDownRefresh())
  },

  async loadOrders() {
    this.setData({ loading: true })
    try {
      const orders = await api.getOrders()
      if (orders && orders.length > 0) {
        // 处理订单数据
        const processedOrders = orders.map(order => this.processOrder(order))
        this.setData({ orders: processedOrders, filteredOrders: processedOrders })
        this.updateTabCounts(processedOrders)
      } else {
        this.setData({ orders: [], filteredOrders: [], tabs: STATUS_TABS.map(t => ({...t, count: 0})) })
      }
    } catch (e) {
      console.error('loadOrders error:', e)
      wx.showToast({ title: '加载失败', icon: 'none' })
    } finally {
      this.setData({ loading: false })
    }
  },

  // 处理订单数据
  processOrder(order) {
    const typeInfo = this.data.typeMap[order.type] || { label: '其他', icon: '📋', class: '' }
    const statusInfo = this.data.statusMap[order.status] || { text: order.status, class: '' }

    // 提取项目信息
    let itemName = order.item_name || order.itemName || ''
    let itemPrice = order.unit_price || order.unitPrice || 0
    let itemSub = ''
    let itemImage = order.item_image || order.itemImage || ''
    let quantity = order.quantity || 1
    let totalPrice = order.actual_price || order.total_price || (itemPrice * quantity)

    // 根据类型设置副标题
    // API返回 type: 'ticket' 表示景点门票，'hotel' 表示酒店，'restaurant' 表示餐饮
    if (order.type === 'hotel') {
      itemSub = order.room_type_name || order.roomTypeName || '标准房'
      itemImage = itemImage || '/images/default/hotel.jpg'
    } else if (order.type === 'attraction' || order.type === 'ticket') {
      itemSub = order.ticket_type_name || order.ticketTypeName || '成人票'
      itemImage = itemImage || '/images/default/attraction.jpg'
    } else if (order.type === 'restaurant') {
      itemSub = '餐饮服务'
      itemImage = itemImage || '/images/default/restaurant.jpg'
    }

    // 格式化日期
    const formatDate = (str) => {
      if (!str) return ''
      const d = new Date(str)
      return `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`
    }

    const formatDateTime = (str) => {
      if (!str) return ''
      const d = new Date(str)
      return `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')} ${String(d.getHours()).padStart(2,'0')}:${String(d.getMinutes()).padStart(2,'0')}`
    }

    return {
      ...order,
      _typeLabel: typeInfo.label,
      _typeIcon: typeInfo.icon,
      _typeClass: typeInfo.class,
      _statusText: statusInfo.text,
      _statusClass: statusInfo.class,
      _itemName: itemName,
      _itemSub: itemSub,
      _itemImage: itemImage,
      _itemPrice: itemPrice,
      _totalPrice: totalPrice,
      _formatDate: formatDate(order.visit_date || order.visitDate || order.check_in_date),
      _createTime: formatDateTime(order.create_time || order.createTime)
    }
  },

  // 更新Tab数量和筛选
  updateTabCounts(orders) {
    const counts = { '': orders.length, pending: 0, paid: 0, used: 0 }
    orders.forEach(order => {
      if (order.status === 'pending') counts.pending++
      else if (order.status === 'paid') counts.paid++
      else if (order.status === 'used') counts.used++
    })
    const tabs = STATUS_TABS.map(tab => ({
      ...tab,
      count: counts[tab.status] || 0
    }))
    // 计算当前筛选结果
    const currentStatus = STATUS_TABS[this.data.activeTab].status
    const filtered = currentStatus 
      ? orders.filter(order => order.status === currentStatus)
      : orders
    this.setData({ tabs, filteredOrders: filtered })
  },

  // Tab切换
  onTabChange(e) {
    const index = e.currentTarget.dataset.index
    const currentStatus = STATUS_TABS[index].status
    const filtered = currentStatus 
      ? this.data.orders.filter(order => order.status === currentStatus)
      : this.data.orders
    this.setData({ activeTab: index, filteredOrders: filtered })
  },

  // 点击订单
  onOrderTap(e) {
    const { id } = e.currentTarget.dataset
    wx.navigateTo({ url: `/pages/order-detail/order-detail?id=${id}` })
  },

  // 去支付
  onPayTap(e) {
    const { id } = e.currentTarget.dataset
    wx.navigateTo({ url: `/pages/order-detail/order-detail?id=${id}` })
  },

  // 取消订单
  onCancelTap(e) {
    const { id } = e.currentTarget.dataset
    wx.showModal({
      title: '确认取消',
      content: '确定要取消该订单吗？',
      success: async (res) => {
        if (res.confirm) {
          wx.showLoading({ title: '取消中...' })
          try {
            await api.cancelOrder(id)
            wx.hideLoading()
            wx.showToast({ title: '已取消', icon: 'success' })
            this.loadOrders()
          } catch (e) {
            wx.hideLoading()
            wx.showToast({ title: '取消失败', icon: 'none' })
          }
        }
      }
    })
  },

  // 去逛逛
  goExplore() {
    wx.switchTab({ url: '/pages/index/index' })
  }
})
