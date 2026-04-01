/**
 * API 璇锋眰灏佽
 * 馃攼 宸蹭慨澶嶏細鍔ㄦ€丄PI鍦板潃銆佹晱鎰熶俊鎭鐞? */

// ==================== API 閰嶇疆 ====================

/**
 * 鑾峰彇API鍩虹鍦板潃
 * 馃攼 鏍规嵁鐜鍔ㄦ€侀€夋嫨锛岀姝㈢‖缂栫爜
 */
function getApiBase() {
  // 鐢熶骇鐜
  if (typeof wx !== 'undefined' && typeof wx.getAccountInfoSync !== 'undefined') {
    const accountInfo = wx.getAccountInfoSync();

    // 灏忕▼搴忕増鏈幆澧冨垽鏂?    if (accountInfo.miniProgram) {
      const envVersion = accountInfo.miniProgram.envVersion;

      switch (envVersion) {
        case 'develop': // 寮€鍙戠増
          return 'http://49.234.51.136/api/user';
        case 'trial': // 浣撻獙鐗?          return 'http://49.234.51.136/api/user';
        case 'release': // 姝ｅ紡鐗?          return 'https://api.wangbnet.top/api/user';
        default:
          return 'http://49.234.51.136/api/user';
      }
    }

    // 灏忔父鎴忕幆澧?    if (accountInfo.plugin) {
      return 'http://49.234.51.136/api/user';
    }
  }

  // 榛樿姝ｅ紡鐜
  return 'http://49.234.51.136/api/user';
}

/**
 * 鑾峰彇浜戝紑鍙戠幆澧僆D
 */
function getCloudEnvId() {
  if (typeof wx !== 'undefined' && wx.cloud) {
    // 浠庡叏灞€閰嶇疆璇诲彇
    return wx.cloud?.init?.env || 'your-cloud-env-id';
  }
  return 'your-cloud-env-id';
}

// ==================== 閰嶇疆 ====================

const API_BASE = getApiBase();
const CLOUD_ENV = getCloudEnvId();
const MOCK = false; // 馃攼 鐢熶骇鐜蹇呴』鍏抽棴Mock

// API瓒呮椂鏃堕棿
const REQUEST_TIMEOUT = 15000; // 15绉?
// ==================== 鏃ュ織閰嶇疆 ====================

/**
 * 馃攼 鐢熶骇鐜涓嶈緭鍑烘晱鎰熸棩蹇? */
const isProduction = () => {
  if (typeof __wxConfig !== 'undefined') {
    return __wxConfig.envVersion === 'release';
  }
  return true;
};

const log = (level, ...args) => {
  if (isProduction()) return;
  console[level]('[API]', new Date().toISOString(), ...args);
};

const logInfo = (...args) => log('info', ...args);
const logError = (...args) => log('error', ...args);

// ==================== Token 绠＄悊 ====================

/**
 * 鑾峰彇鏈湴瀛樺偍鐨凾oken
 */
function getToken() {
  try {
    return wx.getStorageSync('token') || '';
  } catch (e) {
    logError('璇诲彇Token澶辫触:', e.message);
    return '';
  }
}

/**
 * 淇濆瓨Token鍒版湰鍦板瓨鍌? */
function saveToken(token) {
  try {
    if (token) {
      wx.setStorageSync('token', token);
    } else {
      wx.removeStorageSync('token');
    }
  } catch (e) {
    logError('淇濆瓨Token澶辫触:', e.message);
  }
}

/**
 * 娓呴櫎鐧诲綍鐘舵€? */
function clearAuth() {
  try {
    wx.removeStorageSync('token');
    wx.removeStorageSync('userInfo');
  } catch (e) {
    logError('娓呴櫎鐧诲綍鐘舵€佸け璐?', e.message);
  }
}

// ==================== Token杩囨湡澶勭悊 ====================

/**
 * 馃攼 Issue 3 Fix: 澧炲己Token杩囨湡澶勭悊
 * 鏍规嵁褰撳墠椤甸潰鍐冲畾澶勭悊鏂瑰紡锛岄伩鍏嶄腑鏂敤鎴峰叧閿搷浣? */
function handleTokenExpiration(originalUrl, originalMethod, originalData, resolve, reject) {
  // 鑾峰彇褰撳墠椤甸潰淇℃伅
  const pages = getCurrentPages();
  const currentPage = pages.length > 0 ? pages[pages.length - 1] : null;
  const currentRoute = currentPage ? currentPage.route : '';

  // 鍒ゆ柇褰撳墠椤甸潰鏄惁闇€瑕佸己鍒惰烦杞櫥褰?  const needForceLogin = [
    '/pages/orders/orders',
    '/pages/profile/profile',
    '/pages/ticket-wallet/ticket-wallet/ticket-wallet',
    '/pages/pay/pay'
  ].some(p => currentRoute.includes(p));

  clearAuth();

  if (needForceLogin) {
    // 闇€瑕佸己鍒剁櫥褰曠殑椤甸潰锛氫繚瀛樺綋鍓嶇姸鎬侊紝鐧诲綍鍚庤繑鍥?    const redirectUrl = encodeURIComponent(currentRoute + getPageQueryString(currentPage));
    wx.showModal({
      title: '鐧诲綍宸茶繃鏈?,
      content: '鎮ㄧ殑鐧诲綍鐘舵€佸凡杩囨湡锛岄渶瑕侀噸鏂扮櫥褰曟墠鑳界户缁搷浣?,
      confirmText: '閲嶆柊鐧诲綍',
      cancelText: '鍙栨秷',
      success: (res) => {
        if (res.confirm) {
          wx.navigateTo({
            url: `/pages/login/login?redirect=${redirectUrl}`
          });
        }
        reject({ code: 401, message: '鐧诲綍宸茶繃鏈? });
      }
    });
  } else {
    // 闈炲叧閿〉闈細杞婚噺鎻愮ず锛屽欢杩熻烦杞?    wx.showToast({
      title: '鐧诲綍宸茶繃鏈燂紝璇烽噸鏂扮櫥褰?,
      icon: 'none',
      duration: 2000
    });
    setTimeout(() => {
      wx.navigateTo({ url: '/pages/login/login' });
    }, 2000);
    reject({ code: 401, message: '鐧诲綍宸茶繃鏈? });
  }
}

/**
 * 鑾峰彇椤甸潰鏌ヨ鍙傛暟
 */
function getPageQueryString(page) {
  if (!page || !page.options) return '';
  const options = page.options;
  const query = Object.keys(options)
    .map(key => `${key}=${options[key]}`)
    .join('&');
  return query ? '?' + query : '';
}

// ==================== 璇锋眰灏佽 ====================

/**
 * 鍩虹璇锋眰鏂规硶
 * 馃攼 宸叉坊鍔狅細璇锋眰瓒呮椂銆侀敊璇鐞嗐€乀oken鑷姩娉ㄥ叆
 */
function request(url, method = 'GET', data = null) {
  return new Promise((resolve, reject) => {
    // 妫€鏌ョ櫥褰曠姸鎬侊紙鎺掗櫎鐧诲綍鎺ュ彛锛?    const token = getToken();
    const isLoginApi = url.includes('/user/login') || url.includes('/user/register');

    if (!token && !isLoginApi) {
      // 鏈櫥褰曪紝璺宠浆鐧诲綍椤?      wx.showToast({
        title: '璇峰厛鐧诲綍',
        icon: 'none',
        duration: 2000,
        complete: () => {
          setTimeout(() => {
            wx.navigateTo({ url: '/pages/login/login' });
          }, 2000);
        }
      });
      reject({ code: 401, message: '鏈櫥褰? });
      return;
    }

    const header = {
      'Content-Type': 'application/json'
    };

    // 馃攼 Token娉ㄥ叆
    if (token) {
      header['Authorization'] = `Bearer ${token}`;
    }

    // 馃攼 娣诲姞璇锋眰ID锛堢敤浜庢棩蹇楄拷韪級
    const requestId = 'REQ' + Date.now() + Math.random().toString(36).substr(2, 6);
    header['X-Request-Id'] = requestId;

    logInfo(`[${requestId}] ${method} ${url}`, data ? `鏁版嵁: ${JSON.stringify(data).substring(0, 100)}` : '');

    wx.request({
      url: `${API_BASE}${url}`,
      method,
      data,
      header,
      timeout: REQUEST_TIMEOUT,
      success: (res) => {
        logInfo(`[${requestId}] 鍝嶅簲:`, res.statusCode, JSON.stringify(res.data).substring(0, 200));

        if (res.statusCode === 200) {
          const result = res.data;

          // 馃攼 缁熶竴澶勭悊涓氬姟閿欒
          if (result.code !== 0) {
            // Token杩囨湡 - 馃攼 Issue 3 Fix: 澧炲己澶勭悊锛岄伩鍏嶄腑鏂敤鎴峰叧閿搷浣?            if (result.code === 401) {
              handleTokenExpiration(url, method, data, resolve, reject);
              return;
            }
          }

          resolve(result);
        } else if (res.statusCode === 401) {
          // HTTP 401
          handleTokenExpiration(url, method, data, resolve, reject);
        } else {
          logError(`[${requestId}] HTTP閿欒:`, res.statusCode);
          reject({ code: res.statusCode, message: '缃戠粶璇锋眰澶辫触' });
        }
      },
      fail: (err) => {
        logError(`[${requestId}] 璇锋眰澶辫触:`, err.errMsg);
        wx.showToast({
          title: '缃戠粶璇锋眰澶辫触',
          icon: 'none'
        });
        reject({ code: -1, message: err.errMsg || '缃戠粶閿欒' });
      }
    });
  });
}

// ==================== 浜戝嚱鏁拌皟鐢?====================

/**
 * 璋冪敤浜戝嚱鏁? * 馃攼 宸叉坊鍔狅細鐜鏍￠獙銆侀敊璇鐞? */
function callCloud(name, data = {}) {
  return new Promise((resolve, reject) => {
    // 馃攼 鏍￠獙浜戝嚱鏁板悕绉?    if (!name || typeof name !== 'string') {
      logError('浜戝嚱鏁板悕绉版棤鏁?', name);
      reject({ code: -1, message: '浜戝嚱鏁板悕绉版棤鏁? });
      return;
    }

    // 馃攼 闃叉XSS
    const safeName = name.replace(/[^a-zA-Z0-9_-]/g, '');

    logInfo(`璋冪敤浜戝嚱鏁? ${safeName}`, data);

    wx.cloud.callFunction({
      name: safeName,
      data,
      env: CLOUD_ENV,
      timeout: REQUEST_TIMEOUT,
      success: (res) => {
        logInfo(`浜戝嚱鏁板搷搴?[${safeName}]:`, JSON.stringify(res).substring(0, 200));

        if (res.errMsg && res.errMsg.includes('ok')) {
          resolve(res.result);
        } else {
          logError(`浜戝嚱鏁伴敊璇?[${safeName}]:`, res.errMsg);
          reject({ code: -1, message: res.errMsg || '浜戝嚱鏁拌皟鐢ㄥけ璐? });
        }
      },
      fail: (err) => {
        logError(`浜戝嚱鏁拌皟鐢ㄥけ璐?[${safeName}]:`, err.errMsg);
        wx.showToast({
          title: '鏈嶅姟璋冪敤澶辫触',
          icon: 'none'
        });
        reject({ code: -1, message: err.errMsg || '浜戝嚱鏁拌皟鐢ㄥけ璐? });
      }
    });
  });
}

// ==================== API 鏂规硶 ====================

// 棣栭〉鏁版嵁
const getHomeData = () => request('/home/data');
const getBanners = () => request('/banners');

// 鏅偣
const getHotAttractions = () => request('/tickets/hot');
const getAttractionsList = () => request('/tickets/list');
const getAttractionDetail = (id) => request(`/tickets/${id}`);
const getTicketTypes = (id) => request(`/tickets/${id}/ticket-types`);

// 閰掑簵
const getHotels = () => request('/hotels/list');
const getHotelDetail = (id) => request(`/hotels/${id}`);
const getHotelRooms = (id) => request(`/hotels/${id}/rooms`);

// 椁愬巺
const getRestaurants = () => request('/restaurants/list');
const getRestaurantDetail = (id) => request(`/restaurants/${id}`);

// 璁㈠崟
const getOrders = () => request('/orders/');
const getOrderDetail = (id) => request(`/orders/${id}`);
const createOrder = (data) => request('/orders/create', 'POST', data);
const cancelOrder = (id) => request(`/orders/${id}/cancel`, 'PUT');
  const payOrder = (id) => request(`/orders/${id}/confirm`, 'PUT');
  const validateVerifyCode = (code) => request('/verify/code', 'POST', { verifyCode: code });
  const executeVerify = (data) => request('/verify/execute', 'POST', { verifyCode: data.verifyCode });

// 浼樻儬鍒?const getCoupons = () => request('/coupons');
const getAvailableCoupons = () => request('/coupons/available');

// 鏀惰棌
const getFavorites = (type) => request(`/favorites${type ? '?type=' + type : ''}`);
const addFavorite = (data) => request('/favorites/add', 'POST', data);
const removeFavorite = (id) => request('/favorites/remove', 'POST', { id });

// 鐢ㄦ埛
const login = (data) => request('/user/login', 'POST', data);
const register = (data) => request('/user/register', 'POST', data);
const getUserInfo = () => request('/user/info');
const updateUserInfo = (data) => request('/user/update', 'PUT', data);

// 鏍搁攢
const verifyCode = (code) => request('/verify/code', 'POST', { verifyCode: code });

// ==================== Mock 鏁版嵁锛堝紑鍙戠幆澧冪敤锛?====================

// 馃攼 Mock妯″紡妫€鏌?if (MOCK && !isProduction()) {
  logInfo('鈿狅笍 Mock妯″紡宸插紑鍚紝浠呯敤浜庡紑鍙戠幆澧?);

  // 寮€鍙戠幆澧冨彲浠ヤ娇鐢ㄦ湰鍦癕ock鏁版嵁
  const mock = require('./mock.js');
  // 瑕嗙洊API鏂规硶涓篗ock鏂规硶
}

// ==================== 瀵煎嚭 ====================

module.exports = {
  // 鍩虹鏂规硶
  request,
  callCloud,

  // Token绠＄悊
  getToken,
  saveToken,
  clearAuth,

  // 棣栭〉
  getHomeData,
  getBanners,

  // 鏅偣
  getHotAttractions,
  getAttractionsList,
  getAttractionDetail,
  getTicketTypes,

  // 閰掑簵
  getHotels,
  getHotelDetail,
  getHotelRooms,

  // 椁愬巺
  getRestaurants,
  getRestaurantDetail,

  // 璁㈠崟
  getOrders,
  getOrderDetail,
  createOrder,
  cancelOrder,
  payOrder,
  validateVerifyCode,
  executeVerify,

  // 浼樻儬鍒?  getCoupons,
  getAvailableCoupons,

  // 鏀惰棌
  getFavorites,
  addFavorite,
  removeFavorite,

  // 鐢ㄦ埛
  login,
  register,
  getUserInfo,
  updateUserInfo,

  // 鏍搁攢
  verifyCode,

  // 閰嶇疆
  API_BASE,
  CLOUD_ENV,
  MOCK
};
