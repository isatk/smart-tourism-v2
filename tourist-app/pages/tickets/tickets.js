// pages/tickets/tickets.js
const api = require('../../utils/api.js')

Page({
  data: {
    id: null,
    list: [], // 景点列表（无ID模式）
    detail: null, // 景点详情（有ID模式）
    ticketTypes: [],
    currentImageIndex: 0,
    selectedTicketId: null,
    selectedTicket: null,
    quantity: 1,
    visitDate: '',
    minDate: '',
    name: '',
    phone: '',
    idCard: '',
    agreePolicy: false,
    showDatePicker: false,
    introOpen: false,
    currentYear: '',
    currentMonth: '',
    calendarDays: [],
    orderReady: false,
    isSubmitting: false // 🔐 Fix: 防重复提交标志
  },

  onLoad(options) {
    const id = parseInt(options.id || '0')
    this.setData({ id })
    this.initDate()
    // 有ID则加载详情，无ID则显示景点列表
    if (id > 0) {
      this.loadDetail()
      this.loadTickets()
    } else {
      this.loadList()
    }
  },

  initDate() {
    const now = new Date()
    const year = now.getFullYear()
    const month = now.getMonth() + 1
    const day = now.getDate()
    const minDate = `${year}-${String(month).padStart(2,'0')}-${String(day).padStart(2,'0')}`
    this.setData({
      visitDate: minDate,
      minDate,
      currentYear: year,
      currentMonth: month
    })
    this.buildCalendar(year, month, day)
  },

  buildCalendar(year, month, selectedDay) {
    const firstDay = new Date(year, month - 1, 1).getDay()
    const daysInMonth = new Date(year, month, 0).getDate()
    const today = new Date()
    const todayStr = `${today.getFullYear()}-${String(today.getMonth()+1).padStart(2,'0')}-${String(today.getDate()).padStart(2,'0')}`

    let days = []
    // 空白
    for (let i = 0; i < firstDay; i++) {
      days.push({ day: '', disabled: true })
    }
    // 日期
    for (let d = 1; d <= daysInMonth; d++) {
      const dayStr = `${year}-${String(month).padStart(2,'0')}-${String(d).padStart(2,'0')}`
      const isPast = dayStr < todayStr
      const isSelected = dayStr === this.data.visitDate
      days.push({ day: d, disabled: isPast, isSelected })
    }
    this.setData({ calendarDays: days })
  },

  // 加载景点列表（无ID模式）
  async loadList() {
    wx.showLoading({ title: '加载中...' })
    try {
      const attractions = await api.getAttractionsList()
      this.setData({ 
        list: attractions,
        detail: null,
        ticketTypes: []
      })
      wx.setNavigationBarTitle({ title: '景点列表' })
    } catch (e) {
      console.error('loadList error:', e)
    } finally {
      wx.hideLoading()
    }
  },

  async loadDetail() {
    wx.showLoading({ title: '加载中...' })
    try {
      const detail = await api.getAttractionDetail(this.data.id)
      if (detail) {
        this.setData({ detail })
        wx.setNavigationBarTitle({ title: detail.name || '景点详情' })
      }
    } catch (e) {
      console.error('loadDetail error:', e)
    } finally {
      wx.hideLoading()
    }
  },

  async loadTickets() {
    try {
      const ticketTypes = await api.getTicketTypes(this.data.id)
      // P1 Fix TC-004: 数组遍历前增加存在性判断
      if (!ticketTypes || !Array.isArray(ticketTypes)) {
        this.setData({ ticketTypes: [] })
        return
      }
      this.setData({ ticketTypes })
      if (ticketTypes.length > 0) {
        this.selectTicket(ticketTypes[0].id)
      }
    } catch (e) {
      console.error('loadTickets error:', e)
    }
  },

  onBannerChange(e) {
    this.setData({ currentImageIndex: e.detail.current })
  },

  selectTicket(id) {
    const ticket = this.data.ticketTypes.find(t => t.id === id)
    this.setData({ selectedTicketId: id, selectedTicket: ticket })
    this.checkOrderReady()
  },

  onTicketChange(e) {
    this.selectTicket(parseInt(e.currentTarget.dataset.id))
  },

  onNameInput(e) {
    this.setData({ name: e.detail.value })
    this.checkOrderReady()
  },

  onPhoneInput(e) {
    this.setData({ phone: e.detail.value })
    this.checkOrderReady()
  },

  onIdCardInput(e) {
    const value = e.detail.value
    this.setData({ idCard: value })
    // P1 Fix TC-011: 身份证格式校验（15位或18位）
    if (value && !/(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/.test(value)) {
      wx.showToast({ title: '请输入正确的身份证号码', icon: 'none' })
    }
  },

  onPolicyChange(e) {
    this.setData({ agreePolicy: !!e.detail.value.length })
    this.checkOrderReady()
  },

  onQuantityChange(e) {
    const delta = parseInt(e.currentTarget.dataset.delta)
    const newQty = Math.max(1, Math.min(10, this.data.quantity + delta))
    this.setData({ quantity: newQty })
  },

  // 日期选择器
  showDatePickerModal() {
    this.setData({ showDatePicker: true })
  },

  closeDatePicker() {
    this.setData({ showDatePicker: false })
  },

  onMonthPrev() {
    let { currentYear, currentMonth } = this.data
    if (currentMonth === 1) {
      currentMonth = 12; currentYear--
    } else {
      currentMonth--
    }
    this.setData({ currentYear, currentMonth })
    this.buildCalendar(currentYear, currentMonth, 1)
  },

  onMonthNext() {
    let { currentYear, currentMonth } = this.data
    if (currentMonth === 12) {
      currentMonth = 1; currentYear++
    } else {
      currentMonth++
    }
    this.setData({ currentYear, currentMonth })
    this.buildCalendar(currentYear, currentMonth, 1)
  },

  onDayTap(e) {
    const { day, disabled } = e.currentTarget.dataset
    if (disabled || !day) return
    const visitDate = `${this.data.currentYear}-${String(this.data.currentMonth).padStart(2,'0')}-${String(day).padStart(2,'0')}`
    this.setData({ visitDate, showDatePicker: false })
    this.buildCalendar(this.data.currentYear, this.data.currentMonth, day)
  },

  checkOrderReady() {
    const { name, phone, selectedTicket, agreePolicy } = this.data
    const phoneValid = /^1[3-9]\d{9}$/.test(phone)
    const ready = !!(name && phoneValid && selectedTicket && agreePolicy)
    this.setData({ orderReady: ready })
  },

  async submitOrder() {
    // 🔐 Fix: 防止重复提交
    if (this.data.isSubmitting) {
      wx.showToast({ title: '订单提交中，请勿重复点击', icon: 'none' });
      return;
    }

    if (!this.data.orderReady) {
      if (!this.data.name) { wx.showToast({ title: '请填写姓名', icon: 'none' }); return }
      if (!/^1[3-9]\d{9}$/.test(this.data.phone)) { wx.showToast({ title: '请填写正确手机号', icon: 'none' }); return }
      if (!this.data.selectedTicket) { wx.showToast({ title: '请选择票种', icon: 'none' }); return }
      if (!this.data.agreePolicy) { wx.showToast({ title: '请同意预订协议', icon: 'none' }); return }
      return
    }

    this.setData({ isSubmitting: true });

    wx.showLoading({ title: '提交中...' })
    try {
      // 🔐 Issue 2 Fix: 先获取最新价格，确保与后端同步
      let latestTicket;
      try {
        const ticketTypes = await api.getTicketTypes(this.data.id)
        latestTicket = ticketTypes.find(t => t.id === this.data.selectedTicketId)
      } catch (e) {
        latestTicket = this.data.selectedTicket
        console.warn('获取最新票价失败，使用缓存价格:', e)
      }

      if (!latestTicket) {
        wx.hideLoading()
        wx.showToast({ title: '票种已下架，请重新选择', icon: 'none' })
        this.setData({ isSubmitting: false })
        return
      }

      const priceChanged = parseFloat(latestTicket.price) !== parseFloat(this.data.selectedTicket.price)
      if (priceChanged) {
        wx.hideLoading()
        try {
          await new Promise((resolve, reject) => {
            wx.showModal({
              title: '价格已更新',
              content: `票价已从 ¥${this.data.selectedTicket.price} 调整为 ¥${latestTicket.price}，是否继续？`,
              success: (res) => res.confirm ? resolve() : reject('cancel')
            })
          })
          this.setData({ selectedTicket: latestTicket })
          await this.doSubmitOrder(latestTicket)
        } catch (e) {
          if (e !== 'cancel') throw e
        } finally {
          this.setData({ isSubmitting: false })
        }
        return
      }

      await this.doSubmitOrder(latestTicket)
    } catch (e) {
      wx.hideLoading()
      wx.showToast({ title: '提交失败', icon: 'none' })
      console.error('submitOrder error:', e)
    }
    this.setData({ isSubmitting: false });
  },

  // 🔐 Issue 2 Fix: 分离订单创建逻辑，接收最新价格
  async doSubmitOrder(ticket) {
    wx.showLoading({ title: '提交中...' })
    try {
      const order = await api.createOrder({
        type: 'attraction',
        itemId: this.data.id,
        itemName: this.data.detail.name,
        itemImage: this.data.detail.imageUrl,
        ticketTypeId: ticket.id,
        quantity: this.data.quantity,
        unitPrice: ticket.price,  // ✅ 使用后端最新价格
        visitDate: this.data.visitDate,
        contactName: this.data.name,
        contactPhone: this.data.phone,
        idCard: this.data.idCard
      })
      wx.hideLoading()

      if (!order || !order.id) {
        wx.showToast({ title: '订单创建失败', icon: 'none' })
        return
      }

      const orderId = order.id

      // 支付确认（使用最新价格）
      wx.showModal({
        title: '订单已创建',
        content: `订单金额 ¥${ticket.price * this.data.quantity}，是否立即支付？`,
        confirmText: '立即支付',
        cancelText: '稍后支付',
        success: async (res) => {
          if (res.confirm) {
            wx.showLoading({ title: '支付中...' })
            try {
              const payResult = await api.payOrder(orderId)
              wx.hideLoading()
              if (payResult && payResult.verifyCode) {
                wx.showModal({
                  title: '🎉 支付成功',
                  content: `核销码：${payResult.verifyCode}\n请在景区入口出示此码核销`,
                  showCancel: false,
                  confirmText: '我知道了',
                  success: () => {
                    wx.navigateBack()
                  }
                })
              } else {
                wx.showToast({ title: '支付成功', icon: 'success' })
                setTimeout(() => wx.navigateBack(), 1500)
              }
            } catch (e) {
              wx.hideLoading()
              wx.showToast({ title: '支付失败，请稍后重试', icon: 'none' })
            }
          } else {
            wx.showToast({ title: '订单已保存，可稍后支付', icon: 'success' })
            setTimeout(() => wx.navigateBack(), 1500)
          }
        }
      })
    } catch (e) {
      wx.hideLoading()
      wx.showToast({ title: '提交失败', icon: 'none' })
      console.error('doSubmitOrder error:', e)
    }
  },

  navigateBack() {
    wx.navigateBack({ fail: () => wx.switchTab({ url: '/pages/index/index' }) })
  },

  // 列表模式点击景点卡片 - 进入详情
  onAttractionTap(e) {
    const { id } = e.currentTarget.dataset
    wx.navigateTo({ url: `/pages/tickets/tickets?id=${id}` })
  },

  toggleIntro() {
    this.setData({ introOpen: !this.data.introOpen })
  },

  onShareAppMessage() {
    return {
      title: this.data.detail?.name || '游云南',
      path: `/pages/tickets/tickets?id=${this.data.id}`
    }
  }
})
