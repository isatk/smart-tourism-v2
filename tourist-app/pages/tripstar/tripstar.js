// pages/tripstar/tripstar.js
const app = getApp();

Page({
  data: {
    // 搜索表单
    formData: {
      city: '',
      days: 3,
      travelers: 2,
      startDate: '',
      budget: 'moderate'
    },
    
    // 预算选项
    budgetOptions: [
      { label: '💰 经济实惠', value: 'economy' },
      { label: '💵 适中舒适', value: 'moderate' },
      { label: '💎 高端豪华', value: 'luxury' }
    ],
    
    // 特殊需求
    preferences: [],
    preferenceOptions: [
      { label: '👴 带老人', value: 'elder' },
      { label: '👶 带儿童', value: 'child' },
      { label: '👨‍👩‍👧 亲子游', value: 'family' },
      { label: '💑 情侣', value: 'couple' },
      { label: '💼 商务', value: 'business' }
    ],
    
    // 状态
    loading: false,
    progress: 0,
    tripPlan: null,
    
    // AI问答
    messages: [],
    inputText: '',
    quickQuestions: [
      '明天天气怎么样？',
      '景点门票多少钱？',
      '推荐好吃的餐厅',
      '怎么去最方便？'
    ]
  },
  
  onLoad() {
    this.initForm();
  },
  
  // 初始化表单
  initForm() {
    const now = new Date();
    const startDate = now.toISOString().split('T')[0];
    this.setData({
      'formData.startDate': startDate
    });
  },
  
  // 更新表单数据
  onFormInput(e) {
    const { field } = e.currentTarget.dataset;
    const { value } = e.detail;
    this.setData({
      [`formData.${field}`]: value
    });
  },
  
  // 选择偏好
  onPreferenceChange(e) {
    const { values } = e.detail;
    this.setData({
      preferences: values
    });
  },
  
  // 预算选择
  onBudgetChange(e) {
    const { value } = e.detail;
    this.setData({
      'formData.budget': value
    });
  },
  
  // 生成行程
  async generatePlan() {
    const { city, days, travelers, startDate, budget } = this.data.formData;
    
    if (!city) {
      wx.showToast({ title: '请输入目的地', icon: 'none' });
      return;
    }
    
    this.setData({ loading: true, progress: 0, tripPlan: null });
    
    // 模拟进度
    const progressTimer = setInterval(() => {
      if (this.data.progress < 90) {
        this.setData({
          progress: this.data.progress + Math.random() * 15
        });
      }
    }, 500);
    
    try {
      const response = await wx.request({
        url: `${app.globalData.apiBase}/tripstar/generate`,
        method: 'POST',
        data: {
          city,
          days,
          travelers,
          startDate,
          budget,
          query: `${city}旅行，${days}天，${travelers}人`
        }
      });
      
      clearInterval(progressTimer);
      
      if (response.data.code === 0) {
        this.setData({
          progress: 100,
          tripPlan: response.data.data
        });
        wx.showToast({ title: '行程规划完成', icon: 'success' });
      } else {
        wx.showToast({ 
          title: response.data.message || '生成失败', 
          icon: 'none' 
        });
      }
    } catch (error) {
      clearInterval(progressTimer);
      wx.showToast({ title: '请求失败', icon: 'none' });
    } finally {
      setTimeout(() => {
        this.setData({ loading: false });
      }, 500);
    }
  },
  
  // 发送AI问题
  async sendQuestion(e) {
    const question = e.currentTarget.dataset.question || this.data.inputText;
    if (!question) return;
    
    // 添加用户消息
    const messages = [...this.data.messages, {
      role: 'user',
      content: question,
      time: new Date().toLocaleTimeString()
    }];
    
    this.setData({ messages, inputText: '' });
    
    // 添加AI占位消息
    const aiMessage = {
      role: 'ai',
      content: '正在思考...',
      time: new Date().toLocaleTimeString()
    };
    messages.push(aiMessage);
    this.setData({ messages });
    
    try {
      const response = await wx.request({
        url: `${app.globalData.apiBase}/ai/chat`,
        method: 'POST',
        data: { query: question }
      });
      
      if (response.data.code === 0) {
        const lastMessage = messages[messages.length - 1];
        lastMessage.content = response.data.data.answer;
        lastMessage.suggestions = response.data.data.suggestions || [];
      } else {
        const lastMessage = messages[messages.length - 1];
        lastMessage.content = '抱歉，我暂时无法回答这个问题。';
      }
    } catch (error) {
      const lastMessage = messages[messages.length - 1];
      lastMessage.content = '网络异常，请稍后重试。';
    }
    
    this.setData({ messages });
  },
  
  // 输入框输入
  onInput(e) {
    this.setData({ inputText: e.detail.value });
  },
  
  // 快捷问题点击
  onQuickQuestion(e) {
    const { question } = e.currentTarget.dataset;
    this.sendQuestion({ currentTarget: { dataset: { question } } });
  },
  
  // 查看详情
  viewDetail(e) {
    const { id, type } = e.currentTarget.dataset;
    if (type === 'scenic') {
      wx.navigateTo({
        url: `/pages/attraction-detail/attraction-detail?id=${id}`
      });
    } else if (type === 'hotel') {
      wx.navigateTo({
        url: `/pages/hotels/hotel-detail?id=${id}`
      });
    }
  },
  
  // 分享行程
  onShareAppMessage() {
    const { tripPlan } = this.data;
    if (tripPlan) {
      return {
        title: `【${tripPlan.city}】${tripPlan.days}日旅行计划`,
        path: `/pages/tripstar/tripstar`
      };
    }
  }
});
