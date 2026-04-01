// pages/ai-chat/ai-chat.js
const api = require('../../../utils/api.js')

Page({
  data: {
    messages: [],          // 聊天消息列表
    inputValue: '',         // 输入框内容
    isAiTyping: false,      // AI正在输入
    quickQuestions: [
      '云南有哪些必去的景点？',
      '推荐一个适合亲子游的地方',
      '最近的特色餐厅有哪些？',
      '明天天气怎么样？'
    ],
    historyList: [],        // 对话历史记录
    showHistory: false      // 是否显示历史记录面板
  },

  onLoad() {
    this.loadHistory()
    this.addWelcomeMessage()
  },

  // 添加欢迎消息
  addWelcomeMessage() {
    const welcome = {
      id: 'welcome_' + Date.now(),
      role: 'ai',
      content: '您好！我是您的云南旅游智能助手 🌟\n\n可以帮您：\n• 推荐景点、美食、酒店\n• 规划旅游路线\n• 解答旅行问题\n• 预订门票和餐厅\n\n有什么可以帮到您的吗？',
      time: this.formatTime(new Date())
    }
    this.setData({ messages: [welcome] })
  },

  // 加载历史记录
  loadHistory() {
    try {
      const history = wx.getStorageSync('ai_chat_history') || []
      this.setData({ historyList: history })
    } catch (e) {
      console.error('loadHistory error:', e)
    }
  },

  // 保存历史记录
  saveHistory() {
    try {
      const messages = this.data.messages
      if (messages.length <= 1) return // 不保存只有欢迎消息的对话

      const history = this.data.historyList
      const title = messages.find(m => m.role === 'user')?.content?.substring(0, 20) || '新对话'
      const record = {
        id: 'history_' + Date.now(),
        title: title,
        messages: messages,
        updateTime: this.formatTime(new Date())
      }
      history.unshift(record)
      // 只保留最近20条历史
      const trimmed = history.slice(0, 20)
      wx.setStorageSync('ai_chat_history', trimmed)
      this.setData({ historyList: trimmed })
    } catch (e) {
      console.error('saveHistory error:', e)
    }
  },

  // 加载历史对话
  onHistoryItemTap(e) {
    const { id } = e.currentTarget.dataset
    const item = this.data.historyList.find(h => h.id === id)
    if (item) {
      this.setData({ messages: item.messages, showHistory: false })
    }
  },

  // 开始新对话
  onNewChat() {
    this.setData({
      messages: [],
      showHistory: false
    })
    this.addWelcomeMessage()
  },

  // 切换历史面板
  onToggleHistory() {
    this.setData({ showHistory: !this.data.showHistory })
  },

  // 输入框内容变化
  onInputChange(e) {
    this.setData({ inputValue: e.detail.value })
  },

  // 发送消息
  async onSendMessage() {
    const content = this.data.inputValue.trim()
    if (!content) return
    if (this.data.isAiTyping) return

    // 添加用户消息
    const userMsg = {
      id: 'user_' + Date.now(),
      role: 'user',
      content: content,
      time: this.formatTime(new Date())
    }
    const messages = [...this.data.messages, userMsg]
    this.setData({ messages, inputValue: '', isAiTyping: true })

    // TODO: 对接真实AI API
    // const res = await sendMessage(content)
    // const aiMsg = { id: 'ai_' + Date.now(), role: 'ai', content: res.reply, time: this.formatTime(new Date()) }

    // 模拟AI回复（后续替换为真实API）
    setTimeout(() => {
      const aiMsg = {
        id: 'ai_' + Date.now(),
        role: 'ai',
        content: this.getSimulatedReply(content),
        time: this.formatTime(new Date())
      }
      const updatedMessages = [...this.data.messages, aiMsg]
      this.setData({ messages: updatedMessages, isAiTyping: false })
      this.saveHistory()
    }, 1200)
  },

  // 快捷问题点击
  onQuickQuestion(e) {
    const { question } = e.currentTarget.dataset
    this.setData({ inputValue: question })
    this.onSendMessage()
  },

  // 模拟AI回复（后续替换为真实API）
  getSimulatedReply(question) {
    const q = question.toLowerCase()
    if (q.includes('景点') || q.includes('必去')) {
      return '云南必去的景点推荐：\n\n🏔️ **石林** - 世界自然遗产，奇特的喀斯特地貌\n🏔️ **大理古城** - 风花雪月的浪漫之都\n🏔️ **丽江古城** - 艳遇之城的魅力\n🏔️ **玉龙雪山** - 纳西族的神山\n\n您对哪个景点感兴趣？我可以为您详细介绍并预订门票哦~'
    }
    if (q.includes('亲子') || q.includes('小孩')) {
      return '适合亲子游的推荐：\n\n🐼 **云南野生动物园** - 可以近距离接触小动物\n🎢 **七彩云南欢乐世界** - 大型主题乐园\n🏞️ **滇池海埂公园** - 可以喂海鸥，景色优美\n\n需要我帮您查看门票信息吗？'
    }
    if (q.includes('餐厅') || q.includes('美食')) {
      return '云南特色美食推荐：\n\n🍜 **过桥米线** - 云南招牌美食\n🍖 **宣威火腿** - 香而不腻\n🥘 **汽锅鸡** - 原汁原味的滋补佳品\n🍄 **野生菌火锅** - 季节限定美味\n\n请问您想在哪个地区用餐？我可以推荐附近的餐厅~'
    }
    if (q.includes('天气')) {
      return '明天云南多地晴朗☀️，气温15-25℃，适合出行！\n\n建议出行准备：\n• 薄外套（早晚温差大）\n• 防晒霜和墨镜\n• 舒适的步行鞋\n\n需要我帮您规划路线吗？'
    }
    return '感谢您的提问！😊 我正在学习更多知识来帮助您。\n\n您可以尝试问我：\n• 推荐景点\n• 特色美食\n• 天气情况\n• 路线规划\n\n或者直接告诉我您的需求~'
  },

  // 格式化时间
  formatTime(date) {
    const h = date.getHours().toString().padStart(2, '0')
    const m = date.getMinutes().toString().padStart(2, '0')
    return `${h}:${m}`
  },

  // 页面卸载时保存历史
  onUnload() {
    this.saveHistory()
  }
})

/**
 * API预留接口（真实API后续对接）
 * const sendMessage = (msg) => request('/ai/chat', 'POST', { message: msg });
 */
