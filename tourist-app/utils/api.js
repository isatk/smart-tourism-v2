/**
 * API 请求封装
 * 智慧旅游微信小程序
 */

// ==================== API 配置====================

/**
 * 获取API基础地址
 */
function getApiBase() {
  // 生产环境
  if (typeof wx !== 'undefined' && typeof wx.getAccountInfoSync !== 'undefined') {
    const accountInfo = wx.getAccountInfoSync();
    if (accountInfo.miniProgram) {
      const envVersion = accountInfo.miniProgram.envVersion;
      switch (envVersion) {
        case 'develop':
          return 'http://49.234.51.136/api';
        case 'trial':
          return 'http://49.234.51.136/api';
        case 'release':
          return 'https://api.wangbnet.top/api';
        default:
          return 'http://49.234.51.136/api';
      }
    }
    if (accountInfo.plugin) {
      return 'http://49.234.51.136/api';
    }
  }
  return 'http://49.234.51.136/api';
}

// ==================== 请求核心 ====================

const API_BASE = getApiBase();
const REQUEST_TIMEOUT = 15000;

/**
 * 统一请求方法
 */
function request(url, method = 'GET', data = null) {
  return new Promise((resolve, reject) => {
    const token = wx.getStorageSync('token') || '';
    
    wx.request({
      url: `${API_BASE}${url}`,
      method,
      data,
      header: {
        'Content-Type': 'application/json',
        'Authorization': token ? `Bearer ${token}` : ''
      },
      timeout: REQUEST_TIMEOUT,
      success: (res) => {
        if (res.statusCode === 200) {
          const respData = res.data;
          // 检查业务错误码
          if (respData && respData.code !== 0) {
            // 业务错误，拒绝Promise
            reject({ code: respData.code, message: respData.message || '请求失败' });
            return;
          }
          resolve(respData);
        } else if (res.statusCode === 401) {
          wx.removeStorageSync('token');
          wx.navigateTo({ url: '/pages/login/login' });
          reject({ code: 401, message: '未登录' });
        } else {
          reject({ code: res.statusCode, message: '请求失败' });
        }
      },
      fail: (err) => {
        wx.showToast({ title: '网络错误', icon: 'none' });
        reject({ code: -1, message: err.errMsg || '网络错误' });
      }
    });
  });
}

// 便捷方法
request.get = (url, data) => request(url, 'GET', data);
request.post = (url, data) => request(url, 'POST', data);
request.put = (url, data) => request(url, 'PUT', data);
request.delete = (url, data) => request(url, 'DELETE', data);

// ==================== API 方法====================

// 首页数据
const getHomeData = () => request('/home/data');
const getBanners = () => request('/banners');

// 景点
const getHotAttractions = () => request('/attractions?page=1&pageSize=6');
const getAttractionsList = (page = 1) => request(`/attractions?page=${page}&pageSize=10`);
const getAttractionDetail = (id) => request(`/attractions/${id}`);

// 酒店
const getHotels = (page = 1) => request(`/hotels?page=${page}&pageSize=10`);
const getHotelDetail = (id) => request(`/hotels/${id}`);

// 餐厅
const getRestaurants = (page = 1) => request(`/restaurants?page=${page}&pageSize=10`);
const getRestaurantDetail = (id) => request(`/restaurants/${id}`);

// 订单
const getOrders = () => request('/orders');
const getOrderDetail = (id) => request(`/orders/${id}`);
const createOrder = (data) => request('/orders', 'POST', data);
const cancelOrder = (id) => request(`/orders/${id}`, 'PUT', { status: 'cancelled' });
const payOrder = (id) => request(`/orders/${id}/pay`, 'POST');

// 核销
const validateVerifyCode = (code) => request('/verify/code', 'POST', { verifyCode: code });
const executeVerify = (data) => request('/verify/execute', 'POST', data);

// 优惠券
const getCoupons = () => request('/coupons');
const getAvailableCoupons = () => request('/coupons/available');

// 收藏
const getFavorites = (type) => request(`/favorites${type ? '?type=' + type : ''}`);
const addFavorite = (data) => request('/favorites', 'POST', data);
const removeFavorite = (id) => request(`/favorites/${id}`, 'DELETE');

// 用户
const login = (data) => request('/user/login', 'POST', data);
const wechatLogin = (code) => request('/user/wechat-login', 'POST', { code });
const register = (data) => request('/user/register', 'POST', data);
const getUserInfo = () => request('/user/info');
const updateUserInfo = (data) => request('/user/info', 'PUT', data);

// ==================== 导出====================

module.exports = {
  request,
  getHomeData,
  getBanners,
  getHotAttractions,
  getAttractionsList,
  getAttractionDetail,
  getHotels,
  getHotelDetail,
  getRestaurants,
  getRestaurantDetail,
  getOrders,
  getOrderDetail,
  createOrder,
  cancelOrder,
  payOrder,
  validateVerifyCode,
  executeVerify,
  getCoupons,
  getAvailableCoupons,
  getFavorites,
  addFavorite,
  removeFavorite,
  login,
  wechatLogin,
  register,
  getUserInfo,
  updateUserInfo
};
