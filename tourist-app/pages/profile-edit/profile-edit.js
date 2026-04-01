// pages/profile-edit/profile-edit.js
const api = require('../../utils/api.js')

Page({
  data: {
    avatar: '',
    nickName: '',
    phone: '',
    gender: '',
    genderIndex: 0,
    genders: ['未知', '男', '女'],
    isLoading: false
  },

  onLoad() {
    wx.setNavigationBarTitle({ title: '编辑资料' })
    this.loadUserInfo()
  },

  async loadUserInfo() {
    wx.showLoading({ title: '加载中...' })
    try {
      const userInfo = await api.getUserInfo()
      if (userInfo) {
        const genderIndex = this.data.genders.indexOf(userInfo.gender || '未知')
        this.setData({
          avatar: userInfo.avatar || 'https://picsum.photos/120/120?random=99',
          nickName: userInfo.nickname || '',
          phone: userInfo.phone || '',
          gender: userInfo.gender || '未知',
          genderIndex: genderIndex >= 0 ? genderIndex : 0
        })
      }
    } catch (e) {
      console.error('loadUserInfo error:', e)
      wx.showToast({ title: '加载失败', icon: 'none' })
    } finally {
      wx.hideLoading()
    }
  },

  // 选择头像
  onChooseAvatar(e) {
    const { avatarUrl } = e.detail
    this.setData({ avatar: avatarUrl })
    // TODO: 上传头像到服务器
    this.uploadAvatar(avatarUrl)
  },

  // 上传头像
  async uploadAvatar(filePath) {
    wx.showLoading({ title: '上传中...' })
    try {
      // 调用后端上传接口
      const res = await api.request.upload('/upload/avatar', filePath)
      if (res.data && res.data.url) {
        const newAvatarUrl = res.data.url
        this.setData({ avatar: newAvatarUrl })
        // Fix: 更新本地缓存的头像URL，避免返回个人中心后显示旧头像
        try {
          const cached = wx.getStorageSync('userInfo')
          if (cached) {
            wx.setStorageSync('userInfo', { ...cached, avatar: newAvatarUrl })
          }
        } catch (e) { /* ignore cache error */ }
        wx.showToast({ title: '头像上传成功', icon: 'success' })
        return newAvatarUrl
      }
    } catch (e) {
      console.error('uploadAvatar error:', e)
      // 上传失败仍保留本地头像
    } finally {
      wx.hideLoading()
    }
    return null
  },

  // 昵称输入
  onNickNameInput(e) {
    this.setData({ nickName: e.detail.value })
  },

  // 性别选择
  onGenderChange(e) {
    const index = e.detail.value
    this.setData({
      genderIndex: index,
      gender: this.data.genders[index]
    })
  },

  // 保存资料
  async onSave() {
    const { nickName, avatar, gender } = this.data

    if (!nickName || nickName.trim().length === 0) {
      wx.showToast({ title: '请输入昵称', icon: 'none' })
      return
    }

    if (nickName.length > 20) {
      wx.showToast({ title: '昵称不能超过20字', icon: 'none' })
      return
    }

    // Fix: 如果头像是新的本地文件，先上传
    let finalAvatar = avatar
    if (avatar && avatar.startsWith('http') === false && avatar.includes('tmp')) {
      const uploadedUrl = await this.uploadAvatar(avatar)
      if (uploadedUrl) finalAvatar = uploadedUrl
    }

    wx.showLoading({ title: '保存中...' })
    try {
      await api.updateUserProfile({
        nickname: nickName.trim(),
        avatar: finalAvatar,
        gender: gender
      })
      // Fix: 更新本地缓存，避免返回个人中心后显示旧头像
      try {
        const cached = wx.getStorageSync('userInfo')
        if (cached) {
          wx.setStorageSync('userInfo', { ...cached, nickname: nickName.trim(), avatar: finalAvatar, gender: gender })
        }
      } catch (e) { /* ignore cache error */ }
      wx.showToast({ title: '保存成功', icon: 'success' })
      setTimeout(() => {
        wx.navigateBack()
      }, 1500)
    } catch (e) {
      console.error('save error:', e)
      wx.showToast({ title: '保存失败', icon: 'none' })
    } finally {
      wx.hideLoading()
    }
  }
})
