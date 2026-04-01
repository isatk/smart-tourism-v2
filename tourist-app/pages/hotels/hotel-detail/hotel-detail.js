// pages/hotels/hotel-detail/hotel-detail.js
const api = require('../../../utils/api.js')

Page({
  data: {
    id: null,
    hotel: null,
    rooms: [],
    selectedRoom: null,
    checkInDate: '',
    checkOutDate: '',
    nights: 1,
    currentImageIndex: 0,
    name: '',
    phone: '',
    orderReady: false,
    showDatePicker: false,
    datePickerMode: 'checkIn', // 'checkIn' | 'checkOut'
    currentYear: '',
    currentMonth: '',
    calendarDays: [],
    minDate: ''
  },

  onLoad(options) {
    const id = parseInt(options.id || '0')
    this.setData({ id })
    this.initDates()
    if (id > 0) {
      this.loadHotel()
      this.loadRooms()
    }
  },

  initDates() {
    const now = new Date()
    const year = now.getFullYear()
    const month = now.getMonth() + 1
    const day = now.getDate()
    const checkInDate = `${year}-${String(month).padStart(2,'0')}-${String(day).padStart(2,'0')}`

    const checkOut = new Date(now)
    checkOut.setDate(checkOut.getDate() + 1)
    const checkOutDate = `${checkOut.getFullYear()}-${String(checkOut.getMonth()+1).padStart(2,'0')}-${String(checkOut.getDate()).padStart(2,'0')}`

    this.setData({
      checkInDate,
      checkOutDate,
      minDate: checkInDate,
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
    for (let i = 0; i < firstDay; i++) {
      days.push({ day: '', disabled: true })
    }
    for (let d = 1; d <= daysInMonth; d++) {
      const dayStr = `${year}-${String(month).padStart(2,'0')}-${String(d).padStart(2,'0')}`
      const isPast = dayStr < todayStr
      const isSelected = dayStr === this.data.checkInDate || dayStr === this.data.checkOutDate
      days.push({ day: d, disabled: isPast, isSelected })
    }
    this.setData({ calendarDays: days })
  },

  async loadHotel() {
    wx.showLoading({ title: '加载中...' })
    try {
      const hotel = await api.getHotelDetail(this.data.id)
      if (hotel) {
        this.setData({ hotel })
        wx.setNavigationBarTitle({ title: hotel.name || '酒店详情' })
      }
    } catch (e) {
      console.error('loadHotel error:', e)
    } finally {
      wx.hideLoading()
    }
  },

  async loadRooms() {
    try {
      const rooms = await api.getHotelRooms(this.data.id)
      this.setData({ rooms: rooms || [] })
      if (rooms && rooms.length > 0) {
        this.selectRoom(rooms[0].id)
      }
    } catch (e) {
      console.error('loadRooms error:', e)
    }
  },

  onBannerChange(e) {
    this.setData({ currentImageIndex: e.detail.current })
  },

  // Fix: 图片加载失败时使用占位图
  onImageError(e) {
    const { index } = e.currentTarget.dataset
    const images = [...(this.data.hotel.images || [])]
    if (images[index]) {
      images[index] = '/images/default/hotel.jpg'
      this.setData({ 'hotel.images': images })
    }
  },

  onRoomImageError(e) {
    const { id } = e.currentTarget.dataset
    const rooms = this.data.rooms.map(r => {
      if (r.id === id) {
        return { ...r, imageUrl: '/images/default/hotel.jpg' }
      }
      return r
    })
    this.setData({ rooms })
  },

  selectRoom(id) {
    const room = this.data.rooms.find(r => r.id === id)
    this.setData({ selectedRoom: room })
    this.checkOrderReady()
  },

  onNameInput(e) {
    this.setData({ name: e.detail.value })
    this.checkOrderReady()
  },

  onPhoneInput(e) {
    this.setData({ phone: e.detail.value })
    this.checkOrderReady()
  },

  checkOrderReady() {
    const { name, phone, selectedRoom, checkInDate, checkOutDate } = this.data
    const phoneValid = /^1\d{10}$/.test(phone)
    const ready = !!(name && phoneValid && selectedRoom && checkInDate && checkOutDate)
    this.setData({ orderReady: ready })
  },

  showDatePicker(mode) {
    this.setData({ showDatePicker: true, datePickerMode: mode })
  },

  closeDatePicker() {
    this.setData({ showDatePicker: false })
  },

  onMonthPrev() {
    let { currentYear, currentMonth } = this.data
    if (currentMonth === 1) { currentMonth = 12; currentYear-- } else { currentMonth-- }
    this.setData({ currentYear, currentMonth })
    this.buildCalendar(currentYear, currentMonth, 1)
  },

  onMonthNext() {
    let { currentYear, currentMonth } = this.data
    if (currentMonth === 12) { currentMonth = 1; currentYear++ } else { currentMonth++ }
    this.setData({ currentYear, currentMonth })
    this.buildCalendar(currentYear, currentMonth, 1)
  },

  onDayTap(e) {
    const { day, disabled } = e.currentTarget.dataset
    if (disabled || !day) return
    const dateStr = `${this.data.currentYear}-${String(this.data.currentMonth).padStart(2,'0')}-${String(day).padStart(2,'0')}`

    if (this.data.datePickerMode === 'checkIn') {
      // 入住日期不能晚于离店日期
      if (dateStr >= this.data.checkOutDate) {
        const next = new Date(dateStr)
        next.setDate(next.getDate() + 1)
        const newCheckOut = `${next.getFullYear()}-${String(next.getMonth()+1).padStart(2,'0')}-${String(next.getDate()).padStart(2,'0')}`
        this.setData({ checkInDate: dateStr, checkOutDate: newCheckOut })
      } else {
        this.setData({ checkInDate: dateStr })
      }
    } else {
      // 离店日期不能早于入住日期
      if (dateStr <= this.data.checkInDate) {
        wx.showToast({ title: '离店日期需晚于入住日期', icon: 'none' })
        return
      }
      this.setData({ checkOutDate: dateStr })
    }

    this.buildCalendar(this.data.currentYear, this.data.currentMonth, day)
    // 计算晚数
    const inDate = new Date(this.data.checkInDate)
    const outDate = new Date(this.data.datePickerMode === 'checkIn' ? (dateStr >= this.data.checkOutDate ? this.getNextDayStr(dateStr) : this.data.checkOutDate) : dateStr)
    const nights = Math.round((outDate - inDate) / (1000 * 60 * 60 * 24))
    this.setData({ nights: nights || 1, showDatePicker: false })
    this.checkOrderReady()
  },

  getNextDayStr(dateStr) {
    const d = new Date(dateStr)
    d.setDate(d.getDate() + 1)
    return `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`
  },

  async submitOrder() {
    if (!this.data.orderReady) {
      if (!this.data.name) { wx.showToast({ title: '请填写入住人姓名', icon: 'none' }); return }
      if (!/^1\d{10}$/.test(this.data.phone)) { wx.showToast({ title: '请填写正确手机号', icon: 'none' }); return }
      if (!this.data.selectedRoom) { wx.showToast({ title: '请选择房型', icon: 'none' }); return }
      return
    }

    wx.showLoading({ title: '提交中...' })
    try {
      const order = await api.createOrder({
        type: 'hotel',
        itemId: this.data.id,
        itemName: this.data.hotel.name,
        itemImage: this.data.hotel.imageUrl,
        ticketTypeId: this.data.selectedRoom.id,
        quantity: 1,
        unitPrice: this.data.selectedRoom.price,
        checkInDate: this.data.checkInDate,
        checkOutDate: this.data.checkOutDate,
        contactName: this.data.name,
        contactPhone: this.data.phone
      })
      wx.hideLoading()
      wx.showToast({ title: '订单已提交', icon: 'success' })
      setTimeout(() => wx.navigateBack(), 1500)
    } catch (e) {
      wx.hideLoading()
      wx.showToast({ title: '提交失败', icon: 'none' })
    }
  },

  navigateBack() {
    wx.navigateBack({ fail: () => wx.switchTab({ url: '/pages/index/index' }) })
  },

  onShareAppMessage() {
    return {
      title: this.data.hotel?.name || '酒店预订',
      path: `/pages/hotels/hotel-detail/hotel-detail?id=${this.data.id}`
    }
  }
})
