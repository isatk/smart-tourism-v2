// pages/voice-guide/voice-guide.js
const api = require('../../../utils/api.js')

// 模拟语音导览数据（后续替换为真实API）
const mockVoiceList = [
  {
    id: 1,
    title: '石林风景区',
    subtitle: '世界自然遗产·喀斯特地貌',
    coverImage: '/images/voice/shilin.jpg',
    duration: '45:30',
    voiceUrl: '',
    size: '8.5MB',
    downloaded: false,
    playCount: 2341
  },
  {
    id: 2,
    title: '大理古城',
    subtitle: '文献名邦·风花雪月',
    coverImage: '/images/voice/dali.jpg',
    duration: '38:15',
    voiceUrl: '',
    size: '7.2MB',
    downloaded: false,
    playCount: 4521
  },
  {
    id: 3,
    title: '丽江古城',
    subtitle: '世界文化遗产·艳遇之城',
    coverImage: '/images/voice/lijiang.jpg',
    duration: '52:40',
    voiceUrl: '',
    size: '10.1MB',
    downloaded: false,
    playCount: 6230
  },
  {
    id: 4,
    title: '玉龙雪山',
    subtitle: '纳西族神山·冰川奇观',
    coverImage: '/images/voice/yulong.jpg',
    duration: '30:20',
    voiceUrl: '',
    size: '5.8MB',
    downloaded: false,
    playCount: 3890
  },
  {
    id: 5,
    title: '滇池',
    subtitle: '高原明珠·红嘴鸥之乡',
    coverImage: '/images/voice/dianchi.jpg',
    duration: '25:45',
    voiceUrl: '',
    size: '4.9MB',
    downloaded: false,
    playCount: 1876
  }
]

Page({
  data: {
    voiceList: [],
    currentVoice: null,       // 当前播放的语音
    isPlaying: false,          // 是否正在播放
    playProgress: 0,           // 播放进度（0-100）
    playTime: '00:00',         // 当前播放时间
    totalTime: '00:00',       // 总时长
    downloadedList: []         // 已下载列表
  },

  onLoad() {
    this.loadVoiceList()
    this.loadDownloadedList()
  },

  onShow() {
    // 如果有正在播放的语音，更新UI状态
  },

  onHide() {
    // 暂停播放
    this.stopVoice()
  },

  // 加载语音列表
  loadVoiceList() {
    // TODO: 对接真实API
    // const list = await getVoiceList()

    // 模拟数据
    const list = mockVoiceList.map(item => ({
      ...item,
      downloaded: this.data.downloadedList.includes(item.id)
    }))
    this.setData({ voiceList: list })
  },

  // 加载已下载列表
  loadDownloadedList() {
    try {
      const downloaded = wx.getStorageSync('downloaded_voice_list') || []
      this.setData({ downloadedList: downloaded })
    } catch (e) {
      console.error('loadDownloadedList error:', e)
    }
  },

  // 保存已下载列表
  saveDownloadedList(id) {
    try {
      const list = [...this.data.downloadedList]
      if (!list.includes(id)) {
        list.push(id)
        wx.setStorageSync('downloaded_voice_list', list)
        this.setData({ downloadedList: list })
      }
    } catch (e) {
      console.error('saveDownloadedList error:', e)
    }
  },

  // 点击播放/暂停
  onPlayTap(e) {
    const { id } = e.currentTarget.dataset
    const voice = this.data.voiceList.find(v => v.id === id)
    if (!voice) return

    // 如果当前有其他语音在播放，先停止
    if (this.data.currentVoice && this.data.currentVoice.id !== id) {
      this.stopVoice()
    }

    if (this.data.currentVoice && this.data.currentVoice.id === id && this.data.isPlaying) {
      this.pauseVoice()
    } else {
      this.playVoice(voice)
    }
  },

  // 播放语音
  playVoice(voice) {
    // TODO: 真实音频播放使用 innerAudioContext
    // const audio = wx.createInnerAudioContext()
    // audio.src = voice.voiceUrl || ''
    // audio.play()

    this.setData({
      currentVoice: voice,
      isPlaying: true,
      totalTime: voice.duration,
      playProgress: 0,
      playTime: '00:00'
    })

    // 模拟播放进度
    this.simulateProgress(voice)
  },

  // 模拟播放进度
  simulateProgress(voice) {
    let progress = 0
    let currentSeconds = 0
    const totalSeconds = this.parseTimeToSeconds(voice.duration)

    this.progressTimer = setInterval(() => {
      if (!this.data.isPlaying || this.data.currentVoice?.id !== voice.id) {
        clearInterval(this.progressTimer)
        return
      }
      progress += (100 / totalSeconds)
      currentSeconds += 1

      if (progress >= 100) {
        progress = 100
        currentSeconds = totalSeconds
        clearInterval(this.progressTimer)
        this.setData({ isPlaying: false, playProgress: 100, playTime: voice.duration })
        setTimeout(() => { this.onVoiceEnded() }, 500)
        return
      }

      this.setData({
        playProgress: Math.round(progress),
        playTime: this.formatSeconds(currentSeconds)
      })
    }, 1000)
  },

  // 暂停播放
  pauseVoice() {
    if (this.progressTimer) {
      clearInterval(this.progressTimer)
    }
    this.setData({ isPlaying: false })
  },

  // 停止播放
  stopVoice() {
    if (this.progressTimer) {
      clearInterval(this.progressTimer)
    }
    this.setData({
      isPlaying: false,
      currentVoice: null,
      playProgress: 0,
      playTime: '00:00',
      totalTime: '00:00'
    })
  },

  // 语音播放完成
  onVoiceEnded() {
    const voice = this.data.currentVoice
    if (voice) {
      // 增加播放次数
      const list = this.data.voiceList.map(v => {
        if (v.id === voice.id) {
          return { ...v, playCount: v.playCount + 1 }
        }
        return v
      })
      this.setData({ voiceList: list })
    }
    this.stopVoice()
  },

  // 进度条点击
  onProgressTap(e) {
    const { progress } = e.currentTarget.dataset
    if (!this.data.currentVoice) return

    const totalSeconds = this.parseTimeToSeconds(this.data.currentVoice.duration)
    const currentSeconds = Math.round((progress / 100) * totalSeconds)

    this.setData({
      playProgress: progress,
      playTime: this.formatSeconds(currentSeconds)
    })

    // TODO: 真实场景下需要 seek 到对应位置
    // this.audioContext.seek(currentSeconds)
  },

  // 下载语音
  onDownloadTap(e) {
    const { id } = e.currentTarget.dataset
    const voice = this.data.voiceList.find(v => v.id === id)
    if (!voice || voice.downloaded) return

    wx.showLoading({ title: '下载中...' })

    // TODO: 真实下载逻辑
    // wx.downloadFile({
    //   url: voice.voiceUrl,
    //   success: (res) => {
    //     wx.saveFile({ tempFilePath: res.tempFilePath })
    //   }
    // })

    setTimeout(() => {
      wx.hideLoading()
      this.saveDownloadedList(id)
      const list = this.data.voiceList.map(v => {
        if (v.id === id) return { ...v, downloaded: true }
        return v
      })
      this.setData({ voiceList: list })
      wx.showToast({ title: '下载成功', icon: 'success' })
    }, 1500)
  },

  // 工具方法：时间转秒
  parseTimeToSeconds(timeStr) {
    const parts = timeStr.split(':')
    if (parts.length === 2) {
      return parseInt(parts[0]) * 60 + parseInt(parts[1])
    }
    return 0
  },

  // 工具方法：秒转时间字符串
  formatSeconds(totalSeconds) {
    const m = Math.floor(totalSeconds / 60).toString().padStart(2, '0')
    const s = (totalSeconds % 60).toString().padStart(2, '0')
    return `${m}:${s}`
  },

  onUnload() {
    this.stopVoice()
  }
})

/**
 * API预留接口（真实API后续对接）
 * const getVoiceList = () => request('/audio-guide/list');
 */
