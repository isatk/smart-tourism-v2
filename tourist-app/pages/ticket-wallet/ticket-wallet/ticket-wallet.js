// pages/ticket-wallet/ticket-wallet.js
const api = require('../../../utils/api.js')

Page({
  data: {
    activeTab: 'all', // all | ticket | hotel | restaurant
    ticketList: [],
    hotelList: [],
    restaurantList: [],
    selectedTicket: null,
    showVerifyModal: false,
    verifyCode: '',
    isLoading: false,
    emptyText: '暂无电子票'
  },

  onLoad(options) {
    if (options.tab) {
      this.setData({ activeTab: options.tab })
    }
    // 检查登录状态
    if (!wx.getStorageSync('token')) {
      wx.showToast({ title: '请先登录', icon: 'none' })
      setTimeout(() => {
        wx.navigateTo({ url: '/pages/login/login' })
      }, 1500)
      return
    }
    this.loadTickets()
  },

  onShow() {
    if (wx.getStorageSync('token')) {
      this.loadTickets()
    }
  },

  async loadTickets() {
    this.setData({ isLoading: true })
    wx.showLoading({ title: '加载中...' })
    try {
      // 获取所有订单，筛选已支付状态
      const orders = await api.getOrders()
      const now = new Date()

      // 筛选已支付未使用的订单
      const paidOrders = (orders || []).filter(order => {
        return order.status === 'paid'
      })

      // 按业务类型分类
      const ticketList = []   // 景点门票
      const hotelList = []    // 酒店
      const restaurantList = [] // 餐厅

      paidOrders.forEach(order => {
        // 格式化订单数据，统一字段名
        const item = {
          ...order,
          itemId: order.item_id,
          itemName: order.item_name,
          itemImage: order.item_image,
          ticketTypeName: order.ticket_type_name,
          roomTypeName: order.room_type_name,
          verifyCode: order.verify_code,
          actualPrice: order.actual_price,
          totalPrice: order.total_price,
          unitPrice: order.unit_price,
          checkInDate: order.check_in_date,
          checkOutDate: order.check_out_date,
          visitDate: order.visit_date,
          contactName: order.contact_name,
          contactPhone: order.contact_phone,
          _typeLabel: this._getTypeLabel(order.type),
          _typeIcon: this._getTypeIcon(order.type),
          _formatDate: this._formatDate(order.visit_date || order.check_in_date)
        }

        if (order.type === 'ticket') {
          ticketList.push(item)
        } else if (order.type === 'hotel') {
          hotelList.push(item)
        } else if (order.type === 'restaurant') {
          restaurantList.push(item)
        }
      })

      this.setData({
        ticketList,
        hotelList,
        restaurantList,
        isLoading: false
      })
    } catch (e) {
      console.error('loadTickets error:', e)
      this.setData({ isLoading: false })
    } finally {
      wx.hideLoading()
    }
  },

  // 获取类型标签
  _getTypeLabel(type) {
    const labels = {
      'ticket': '景点门票',
      'hotel': '酒店预订',
      'restaurant': '餐饮消费'
    }
    return labels[type] || '其他'
  },

  // 获取类型图标
  _getTypeIcon(type) {
    const icons = {
      'ticket': '🏔️',
      'hotel': '🏨',
      'restaurant': '🍜'
    }
    return icons[type] || '📋'
  },

  // 格式化日期
  _formatDate(dateStr) {
    if (!dateStr) return '不限日期'
    const date = new Date(dateStr)
    const month = date.getMonth() + 1
    const day = date.getDate()
    const weekDay = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'][date.getDay()]
    return `${month}月${day}日 ${weekDay}`
  },

  // Tab切换
  switchTab(e) {
    const tab = e.currentTarget.dataset.tab
    this.setData({ activeTab: tab })
  },

  // 获取当前列表
  getCurrentList() {
    const { activeTab, ticketList, hotelList, restaurantList } = this.data
    if (activeTab === 'ticket') return ticketList
    if (activeTab === 'hotel') return hotelList
    if (activeTab === 'restaurant') return restaurantList
    // all - 合并所有
    return [...ticketList, ...hotelList, ...restaurantList]
  },

  // 计算总数量
  getTotalCount() {
    return this.data.ticketList.length + this.data.hotelList.length + this.data.restaurantList.length
  },

  // 点击电子票卡片 - 展开核销码
  onTicketTap(e) {
    const ticket = e.currentTarget.dataset.ticket
    if (!ticket) return
    this.setData({
      selectedTicket: ticket,
      showVerifyModal: true,
      verifyCode: ticket.verifyCode || ticket.orderNo || ''
    })
  },

  closeVerifyModal() {
    this.setData({
      showVerifyModal: false,
      selectedTicket: null,
      verifyCode: ''
    })
  },

  // 复制核销码
  copyVerifyCode() {
    if (!this.data.verifyCode) return
    wx.setClipboardData({
      data: this.data.verifyCode,
      success: () => {
        wx.showToast({ title: '已复制核销码', icon: 'success' })
      }
    })
  },

  // 预览二维码
  previewQrCode() {
    const ticket = this.data.selectedTicket
    if (!ticket) return
    if (ticket.qrCodeUrl) {
      wx.previewImage({
        urls: [ticket.qrCodeUrl],
        current: ticket.qrCodeUrl
      })
    } else {
      this.generateQRCode()
    }
  },

  async generateQRCode() {
    const ticket = this.data.selectedTicket
    if (!ticket) return
    wx.showLoading({ title: '生成中...' })
    try {
      const res = await api.request.post('/orders/qrcode', {
        orderId: ticket.id,
        verifyCode: ticket.verifyCode || ticket.orderNo
      })
      wx.hideLoading()
      if (res.data && res.data.qrCodeUrl) {
        wx.previewImage({
          urls: [res.data.qrCodeUrl],
          current: res.data.qrCodeUrl
        })
      }
    } catch (e) {
      wx.hideLoading()
      wx.showToast({ title: '生成失败', icon: 'none' })
    }
  },

  onShareAppMessage() {
    return {
      title: '我的电子票夹',
      path: '/pages/ticket-wallet/ticket-wallet'
    }
  }
})
