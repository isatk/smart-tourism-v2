// pages/dining/dining-detail/dining-detail.js
const api = require('../../../utils/api.js')

Page({
  data: {
    id: null,
    restaurant: null,
    menu: [],
    categories: [],
    activeCategory: 0,
    cart: {}, // { itemId: { item, quantity } }
    cartTotal: 0,
    cartCount: 0,
    showCart: false,
    name: '',
    phone: '',
    orderReady: false,
    currentImageIndex: 0
  },

  onLoad(options) {
    const id = parseInt(options.id || '0')
    this.setData({ id })
    if (id > 0) {
      this.loadRestaurant()
      this.loadMenu()
    }
  },

  async loadRestaurant() {
    wx.showLoading({ title: '加载中...' })
    try {
      const restaurant = await api.getRestaurantDetail(this.data.id)
      if (restaurant) {
        this.setData({ restaurant })
        wx.setNavigationBarTitle({ title: restaurant.name || '餐厅详情' })
      }
    } catch (e) {
      console.error('loadRestaurant error:', e)
    } finally {
      wx.hideLoading()
    }
  },

  async loadMenu() {
    try {
      const menu = await api.getRestaurantMenu(this.data.id)
      this.setData({ menu: menu || [] })
    } catch (e) {
      console.error('loadMenu error:', e)
      // 如果没有菜单接口，用 restaurant 自身的菜品数据
      const rest = this.data.restaurant
      if (rest && rest.menu) {
        this.setData({ menu: rest.menu })
      }
    }
  },

  onBannerChange(e) {
    this.setData({ currentImageIndex: e.detail.current })
  },

  // Fix: 电话拨打前先确认
  onCallRestaurant() {
    const phone = this.data.restaurant?.phone
    if (!phone) {
      wx.showToast({ title: '暂无联系电话', icon: 'none' })
      return
    }
    wx.showModal({
      title: '拨打电话',
      content: `确定要拨打 ${phone} 吗？`,
      confirmText: '拨打',
      cancelText: '取消',
      success: (res) => {
        if (res.confirm) {
          wx.makePhoneCall({ phoneNumber: String(phone) })
        }
      }
    })
  },

  onCategoryChange(e) {
    const id = parseInt(e.currentTarget.dataset.id)
    this.setData({ activeCategory: id })
  },

  addToCart(e) {
    const item = e.currentTarget.dataset.item
    const { cart } = this.data
    if (cart[item.id]) {
      cart[item.id].quantity++
    } else {
      cart[item.id] = { item, quantity: 1 }
    }
    this.refreshCart()
  },

  removeFromCart(e) {
    const id = e.currentTarget.dataset.id
    const { cart } = this.data
    if (!cart[id]) return
    if (cart[id].quantity > 1) {
      cart[id].quantity--
    } else {
      delete cart[id]
    }
    this.refreshCart()
  },

  refreshCart() {
    const { cart } = this.data
    const items = Object.values(cart)
    const cartCount = items.reduce((sum, c) => sum + c.quantity, 0)
    const cartTotal = items.reduce((sum, c) => sum + c.item.price * c.quantity, 0)
    this.setData({ cart: { ...cart }, cartCount, cartTotal })
  },

  toggleCart() {
    this.setData({ showCart: !this.data.showCart })
  },

  clearCart() {
    this.setData({ cart: {}, cartTotal: 0, cartCount: 0, showCart: false })
    wx.showToast({ title: '已清空购物车', icon: 'success' })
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
    const { name, phone, cartCount } = this.data
    const phoneValid = /^1\d{10}$/.test(phone)
    const ready = !!(name && phoneValid && cartCount > 0)
    this.setData({ orderReady: ready })
  },

  async submitOrder() {
    if (!this.data.orderReady) {
      if (!this.data.name) { wx.showToast({ title: '请填写姓名', icon: 'none' }); return }
      if (!/^1\d{10}$/.test(this.data.phone)) { wx.showToast({ title: '请填写正确手机号', icon: 'none' }); return }
      if (this.data.cartCount === 0) { wx.showToast({ title: '请先选择菜品', icon: 'none' }); return }
      return
    }

    const { cart, restaurant, name, phone } = this.data
    const cartItems = Object.values(cart)

    // 汇总总金额
    const totalPrice = cartItems.reduce((sum, c) => sum + c.item.price * c.quantity, 0)
    // 构造订单菜品描述
    const itemNames = cartItems.map(c => `${c.item.name}×${c.quantity}`).join('，')

    wx.showLoading({ title: '提交中...' })
    try {
      const order = await api.createOrder({
        type: 'restaurant',
        itemId: this.data.id,
        itemName: restaurant.name,
        itemImage: restaurant.imageUrl,
        ticketTypeId: 0,
        quantity: cartItems.reduce((sum, c) => sum + c.quantity, 0),
        unitPrice: totalPrice / cartItems.reduce((sum, c) => sum + c.quantity, 0),
        visitDate: '',
        contactName: name,
        contactPhone: phone,
        remark: itemNames
      })
      wx.hideLoading()
      wx.showToast({ title: '订单已提交', icon: 'success' })
      this.clearCart()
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
      title: this.data.restaurant?.name || '餐厅预订',
      path: `/pages/dining/dining-detail/dining-detail?id=${this.data.id}`
    }
  }
})
