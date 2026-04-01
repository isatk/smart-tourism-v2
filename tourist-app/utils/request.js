/**
 * 网络请求封装
 * 基于 wx.request 封装，支持拦截器、Mock数据
 * 如果 URL 已包含完整地址（如 http://192.168.1.69:3001），则直接使用
 */

const request = (options) => {
  return new Promise((resolve, reject) => {
    const app = getApp()
    const token = wx.getStorageSync('token') || ''

    // 拼接 URL：如果 options.url 已是完整地址（http:// 开头）则直接使用
    let url = options.url
    if (url && !url.startsWith('http://') && !url.startsWith('https://')) {
      url = (app.globalData.baseUrl || 'http://192.168.1.69:3001/api') + url
    }

    wx.request({
      url: url,
      method: options.method || 'GET',
      data: options.data || {},
      header: {
        'Content-Type': 'application/json',
        'Authorization': token ? `Bearer ${token}` : '',
        ...options.header
      },
      timeout: options.timeout || 15000,
      success: (res) => {
        if (res.statusCode === 200) {
          resolve(res.data)
        } else if (res.statusCode === 401) {
          // token 过期
          wx.removeStorageSync('token')
          reject({ code: 401, message: '未授权，请重新登录' })
        } else {
          reject(res.data || { code: res.statusCode, message: '请求失败' })
        }
      },
      fail: (err) => {
        wx.showToast({ title: '网络错误', icon: 'none' })
        reject({ code: -1, message: '网络请求失败' })
      }
    })
  })
}

// GET 请求
const get = (url, data, options = {}) => {
  return request({ url, method: 'GET', data, ...options })
}

// POST 请求
const post = (url, data, options = {}) => {
  return request({ url, method: 'POST', data, ...options })
}

// PUT 请求
const put = (url, data, options = {}) => {
  return request({ url, method: 'PUT', data, ...options })
}

// 文件上传
const upload = (url, filePath, name = 'file') => {
  return new Promise((resolve, reject) => {
    const app = getApp()
    const token = wx.getStorageSync('token') || ''
    const fullUrl = (app.globalData.baseUrl || 'http://192.168.1.69:3001/api').replace('/api', '') + url

    wx.uploadFile({
      url: fullUrl,
      filePath: filePath,
      name: name,
      header: {
        'Authorization': token ? `Bearer ${token}` : ''
      },
      success: (res) => {
        if (res.statusCode === 200) {
          const data = JSON.parse(res.data)
          resolve(data)
        } else {
          reject({ code: res.statusCode, message: '上传失败' })
        }
      },
      fail: (err) => {
        wx.showToast({ title: '上传失败', icon: 'none' })
        reject({ code: -1, message: '上传失败' })
      }
    })
  })
}

module.exports = {
  request,
  get,
  post,
  put,
  upload
}
