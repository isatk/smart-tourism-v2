// pages/order-detail/order-detail.js
const api = require('../../utils/api.js')

Page({
  data: {
    order: null,
    loading: false,
    isDemo: false,  // 演示模式
    orderId: null,
    
    typeMap: {
      'attraction': { label: '景点门票', icon: '🏔️', class: 'type-attraction' },
      'ticket': { label: '景点门票', icon: '🏔️', class: 'type-attraction' },
      'hotel': { label: '酒店预订', icon: '🏨', class: 'type-hotel' },
      'restaurant': { label: '餐饮消费', icon: '🍜', class: 'type-restaurant' }
    },
    
    statusMap: {
      'pending': { text: '待支付', class: 'status-pending', icon: '⏰' },
      'paid': { text: '待使用', class: 'status-paid', icon: '🎫' },
      'used': { text: '已完成', class: 'status-used', icon: '✅' },
      'cancelled': { text: '已取消', class: 'status-cancelled', icon: '❌' }
    }
  },

  onLoad(options) {
    if (options.id) {
      this.setData({ orderId: options.id })
      this.loadOrderDetail(options.id)
    } else if (options.status) {
      // 演示模式 - 显示指定状态的订单
      this.setData({ demoStatus: options.status })
      this.showDemoData()
    } else {
      // 无ID时显示演示数据
      this.showDemoData()
    }
  },

  // 显示演示数据
  showDemoData() {
    // 根据状态显示不同的演示数据
    const status = this.data.demoStatus || 'pending'
    
    const demoOrders = {
      pending: {
        id: 1,
        order_no: 'ORD20260327001',
        type: 'attraction',
        item_name: '石林风景区',
        item_image: 'https://picsum.photos/400/300?random=1',
        ticket_type_name: '成人票',
        unit_price: 175,
        quantity: 2,
        total_price: 350,
        discount: 20,
        actual_price: 330,
        status: 'pending',
        contact_name: '张三',
        contact_phone: '138****8888',
        visit_date: '2026-04-05',
        create_time: '2026-03-27T10:20:00Z',
        verify_code: ''
      },
      paid: {
        id: 2,
        order_no: 'ORD20260327002',
        type: 'hotel',
        item_name: '昆明半岛酒店',
        item_image: 'https://picsum.photos/400/300?random=2',
        room_type_name: '豪华套房',
        unit_price: 888,
        quantity: 1,
        total_price: 888,
        discount: 0,
        actual_price: 888,
        status: 'paid',
        contact_name: '张三',
        contact_phone: '138****8888',
        check_in_date: '2026-04-10',
        check_out_date: '2026-04-12',
        create_time: '2026-03-26T14:30:00Z',
        pay_time: '2026-03-26T14:35:00Z',
        verify_code: 'HTEL2026'
      },
      used: {
        id: 3,
        order_no: 'ORD20260327003',
        type: 'restaurant',
        item_name: '昆明老街餐厅',
        item_image: 'https://picsum.photos/400/300?random=3',
        unit_price: 68,
        quantity: 3,
        total_price: 204,
        discount: 0,
        actual_price: 204,
        status: 'used',
        contact_name: '张三',
        contact_phone: '138****8888',
        visit_date: '2026-03-25',
        create_time: '2026-03-25T12:00:00Z',
        pay_time: '2026-03-25T12:05:00Z',
        use_time: '2026-03-25T18:30:00Z',
        verify_code: 'REST2026'
      }
    }
    
    const demoOrder = demoOrders[status] || demoOrders.pending
    this.processOrderData(demoOrder)
    this.setData({ order: demoOrder, isDemo: true })
  },

  // 加载订单详情
  async loadOrderDetail(id) {
    wx.showLoading({ title: '加载中...' })
    try {
      const order = await api.getOrderDetail(id)
      if (order) {
        this.processOrderData(order)
        this.setData({ order, isDemo: false, loading: false })
      } else {
        // API无数据时显示演示
        this.showDemoData()
      }
    } catch (e) {
      console.error('loadOrderDetail error:', e)
      // API失败时显示演示
      this.showDemoData()
    } finally {
      wx.hideLoading()
    }
  },

  // 处理订单数据
  processOrderData(order) {
    const typeInfo = this.data.typeMap[order.type] || { label: '其他', icon: '📋', class: '' }
    const statusInfo = this.data.statusMap[order.status] || { text: order.status, icon: '📋', class: '' }
    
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
    
    // 设置展示数据
    order._typeLabel = typeInfo.label
    order._typeIcon = typeInfo.icon
    order._typeClass = typeInfo.class
    order._statusText = statusInfo.text
    order._statusClass = statusInfo.class
    order._statusIcon = statusInfo.icon
    
    order._itemName = itemName
    order._itemPrice = itemPrice
    order._itemSub = itemSub
    order._itemImage = itemImage
    order._totalPrice = totalPrice
    
    order._formatDate = formatDate(order.visit_date || order.visitDate || order.check_in_date)
    order._createTime = formatDateTime(order.create_time || order.createTime)
    order._payTime = formatDateTime(order.pay_time || order.payTime)
    order._useTime = formatDateTime(order.use_time || order.useTime)
    
    // 生成二维码URL
    if (order.verify_code) {
      order._qrcodeUrl = `https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${encodeURIComponent(order.verify_code)}`
    }
  },

  // 复制核销码
  onCopyCode() {
    const code = this.data.order.verify_code
    if (!code) return
    wx.setClipboardData({
      data: code,
      success: () => {
        wx.showToast({ title: '已复制核销码', icon: 'success' })
      }
    })
  },

  // 预览二维码
  onPreviewQrcode() {
    const url = this.data.order._qrcodeUrl
    if (!url) return
    wx.previewImage({
      urls: [url],
      current: url
    })
  },

  // 查看详情
  onViewDetail() {
    const order = this.data.order
    if (!order || this.data.isDemo) return
    
    if (order.type === 'attraction' || order.type === 'ticket') {
      wx.navigateTo({ url: `/pages/tickets/tickets?id=${order.item_id || order.itemId}` })
    } else if (order.type === 'hotel') {
      wx.navigateTo({ url: `/pages/hotels/hotel-detail/hotel-detail?id=${order.item_id || order.itemId}` })
    } else if (order.type === 'restaurant') {
      wx.navigateTo({ url: `/pages/dining/dining-detail/dining-detail?id=${order.item_id || order.itemId}` })
    }
  },

  // 支付订单
  onPay() {
    if (this.data.isDemo) {
      wx.showToast({ title: '演示模式不能支付', icon: 'none' })
      return
    }
    
    const order = this.data.order
    if (!order) return
    
    wx.showModal({
      title: '确认支付',
      content: `确认支付 ¥${order._totalPrice || order.actual_price || order.total_price}？`,
      success: async (res) => {
        if (res.confirm) {
          wx.showLoading({ title: '支付中...' })
          try {
            await api.payOrder(order.id)
            wx.hideLoading()
            wx.showToast({ title: '支付成功', icon: 'success' })
            // 刷新
            this.loadOrderDetail(order.id)
          } catch (e) {
            wx.hideLoading()
            wx.showToast({ title: '支付失败', icon: 'none' })
          }
        }
      }
    })
  },

  // 取消订单
  onCancel() {
    if (this.data.isDemo) {
      wx.showToast({ title: '演示模式不能取消', icon: 'none' })
      return
    }
    
    const order = this.data.order
    if (!order) return
    
    wx.showModal({
      title: '确认取消',
      content: '确定要取消该订单吗？',
      success: async (res) => {
        if (res.confirm) {
          wx.showLoading({ title: '取消中...' })
          try {
            await api.cancelOrder(order.id)
            wx.hideLoading()
            wx.showToast({ title: '已取消', icon: 'success' })
            setTimeout(() => wx.navigateBack(), 1500)
          } catch (e) {
            wx.hideLoading()
            wx.showToast({ title: '取消失败', icon: 'none' })
          }
        }
      }
    })
  },

  onShareAppMessage() {
    const order = this.data.order
    return {
      title: `我的${order._typeLabel || ''}订单`,
      path: `/pages/order-detail/order-detail?id=${order.id}`
    }
  }
})
