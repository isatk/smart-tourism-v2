// components/recommend-card/recommend-card.js
Component({
  properties: {
    // 推荐项数据
    item: {
      type: Object,
      value: {}
    },
    // 类型：attraction | hotel | restaurant
    type: {
      type: String,
      value: 'attraction'
    },
    // 是否显示价格
    showPrice: {
      type: Boolean,
      value: true
    },
    // 是否显示评分
    showRating: {
      type: Boolean,
      value: true
    },
    // 是否显示标签
    showTags: {
      type: Boolean,
      value: true
    },
    // 是否显示距离
    showDistance: {
      type: Boolean,
      value: false
    },
    // 卡片尺寸：normal | small | large
    size: {
      type: String,
      value: 'normal'
    },
    // 是否显示底部信息
    showBottom: {
      type: Boolean,
      value: true
    }
  },

  data: {
    // 内部计算属性
    typeIcon: '',
    priceText: '',
    ratingText: '',
    tagsText: '',
    distanceText: ''
  },

  observers: {
    'item, type': function(item, type) {
      this.computeDisplay(item, type)
    }
  },

  methods: {
    // 计算展示属性
    computeDisplay(item, type) {
      let typeIcon = ''
      if (type === 'attraction') typeIcon = '🏔️'
      else if (type === 'hotel') typeIcon = '🏨'
      else if (type === 'restaurant') typeIcon = '🍜'

      // 价格文本
      let priceText = ''
      if (item.price !== undefined && item.price !== null) {
        if (item.price === 0) {
          priceText = '免费'
        } else {
          priceText = `¥${item.price}`
        }
      }

      // 评分文本
      let ratingText = ''
      if (item.rating !== undefined && item.rating !== null) {
        ratingText = item.rating.toString()
      }

      // 标签文本
      let tagsText = ''
      if (item.tags && item.tags.length > 0) {
        tagsText = item.tags.slice(0, 2).join(' · ')
      }

      // 距离文本
      let distanceText = ''
      if (item.distance !== undefined && item.distance !== null) {
        if (item.distance < 1) {
          distanceText = `${(item.distance * 1000).toFixed(0)}m`
        } else {
          distanceText = `${item.distance.toFixed(1)}km`
        }
      }

      this.setData({
        typeIcon,
        priceText,
        ratingText,
        tagsText,
        distanceText
      })
    },

    // 点击卡片
    onCardTap() {
      const { id, type } = this.data
      const item = this.data.item
      if (!id) return

      let url = ''
      if (type === 'attraction') {
        url = `/pages/tickets/tickets?id=${id}`
      } else if (type === 'hotel') {
        url = `/pages/hotels/hotel-detail/hotel-detail?id=${id}`
      } else if (type === 'restaurant') {
        url = `/pages/dining/dining-detail/dining-detail?id=${id}`
      }

      if (url) {
        wx.navigateTo({ url })
      }

      // 触发自定义事件
      this.triggerEvent('tap', { id, type, item })
    }
  }
})
