/**
 * TripStar模拟数据API
 * 提供100+条模拟数据用于测试
 */

const express = require('express');
const router = express.Router();
const tripstarData = require('./tripstar_data.json');

// ============ 景点API ============

/**
 * GET /api/tripstar/attractions
 * 获取景点列表
 */
router.get('/attractions', (req, res) => {
  const { city, type, keyword, page = 1, limit = 10 } = req.query;
  
  let attractions = [...tripstarData.attractions];
  
  // 城市筛选
  if (city) {
    attractions = attractions.filter(a => a.city.includes(city));
  }
  
  // 类型筛选
  if (type) {
    attractions = attractions.filter(a => a.type === type);
  }
  
  // 关键词搜索
  if (keyword) {
    attractions = attractions.filter(a => 
      a.name.includes(keyword) || 
      a.tags.includes(keyword)
    );
  }
  
  // 分页
  const start = (page - 1) * limit;
  const end = start + parseInt(limit);
  const paginated = attractions.slice(start, end);
  
  res.json({
    code: 0,
    message: 'success',
    data: {
      list: paginated,
      total: attractions.length,
      page: parseInt(page),
      limit: parseInt(limit)
    }
  });
});

/**
 * GET /api/tripstar/attractions/:id
 * 获取景点详情
 */
router.get('/attractions/:id', (req, res) => {
  const { id } = req.params;
  const attraction = tripstarData.attractions.find(a => a.id === parseInt(id));
  
  if (!attraction) {
    return res.status(404).json({
      code: 4041,
      message: '景点不存在'
    });
  }
  
  res.json({
    code: 0,
    message: 'success',
    data: attraction
  });
});

// ============ 酒店API ============

/**
 * GET /api/tripstar/hotels
 * 获取酒店列表
 */
router.get('/hotels', (req, res) => {
  const { city, type, minPrice, maxPrice, page = 1, limit = 10 } = req.query;
  
  let hotels = [...tripstarData.hotels];
  
  if (city) {
    hotels = hotels.filter(h => h.city.includes(city));
  }
  
  if (type) {
    hotels = hotels.filter(h => h.type === type);
  }
  
  if (minPrice) {
    hotels = hotels.filter(h => h.price >= parseInt(minPrice));
  }
  
  if (maxPrice) {
    hotels = hotels.filter(h => h.price <= parseInt(maxPrice));
  }
  
  const start = (page - 1) * limit;
  const paginated = hotels.slice(start, start + parseInt(limit));
  
  res.json({
    code: 0,
    message: 'success',
    data: {
      list: paginated,
      total: hotels.length,
      page: parseInt(page),
      limit: parseInt(limit)
    }
  });
});

// ============ 餐厅API ============

/**
 * GET /api/tripstar/restaurants
 * 获取餐厅列表
 */
router.get('/restaurants', (req, res) => {
  const { city, type, keyword, page = 1, limit = 10 } = req.query;
  
  let restaurants = [...tripstarData.restaurants];
  
  if (city) {
    restaurants = restaurants.filter(r => r.city.includes(city));
  }
  
  if (type) {
    restaurants = restaurants.filter(r => r.type === type);
  }
  
  if (keyword) {
    restaurants = restaurants.filter(r => 
      r.name.includes(keyword) || 
      r.specialty.includes(keyword)
    );
  }
  
  const start = (page - 1) * limit;
  const paginated = restaurants.slice(start, start + parseInt(limit));
  
  res.json({
    code: 0,
    message: 'success',
    data: {
      list: paginated,
      total: restaurants.length,
      page: parseInt(page),
      limit: parseInt(limit)
    }
  });
});

// ============ 路线API ============

/**
 * GET /api/tripstar/routes
 * 获取旅游路线
 */
router.get('/routes', (req, res) => {
  const { city, days, difficulty, page = 1, limit = 10 } = req.query;
  
  let routes = [...tripstarData.routes];
  
  if (city) {
    routes = routes.filter(r => r.city.includes(city));
  }
  
  if (days) {
    routes = routes.filter(r => r.days === parseInt(days));
  }
  
  if (difficulty) {
    routes = routes.filter(r => r.difficulty === difficulty);
  }
  
  const start = (page - 1) * limit;
  const paginated = routes.slice(start, start + parseInt(limit));
  
  res.json({
    code: 0,
    message: 'success',
    data: {
      list: paginated,
      total: routes.length,
      page: parseInt(page),
      limit: parseInt(limit)
    }
  });
});

// ============ 客流数据API ============

/**
 * GET /api/tripstar/flow
 * 获取客流数据
 */
router.get('/flow', (req, res) => {
  const { city, startDate, endDate } = req.query;
  
  let flowData = [...tripstarData.flow_data];
  
  if (city) {
    flowData = flowData.filter(f => f.city.includes(city));
  }
  
  if (startDate) {
    flowData = flowData.filter(f => f.date >= startDate);
  }
  
  if (endDate) {
    flowData = flowData.filter(f => f.date <= endDate);
  }
  
  // 计算统计
  const total = flowData.reduce((sum, f) => sum + f.total_visitors, 0);
  const avgStay = flowData.reduce((sum, f) => sum + f.avg_stay, 0) / flowData.length;
  
  res.json({
    code: 0,
    message: 'success',
    data: {
      list: flowData,
      stats: {
        total_visitors: total,
        avg_stay: avgStay.toFixed(1)
      }
    }
  });
});

// ============ 搜索API ============

/**
 * GET /api/tripstar/search
 * 统一搜索
 */
router.get('/search', (req, res) => {
  const { keyword, city } = req.query;
  
  if (!keyword) {
    return res.status(400).json({
      code: 4001,
      message: '缺少keyword参数'
    });
  }
  
  const results = {
    attractions: [],
    hotels: [],
    restaurants: [],
    routes: []
  };
  
  // 搜索景点
  tripstarData.attractions.forEach(a => {
    if (a.name.includes(keyword) || a.tags.includes(keyword)) {
      if (!city || a.city.includes(city)) {
        results.attractions.push(a);
      }
    }
  });
  
  // 搜索酒店
  tripstarData.hotels.forEach(h => {
    if (h.name.includes(keyword) || h.type.includes(keyword)) {
      if (!city || h.city.includes(city)) {
        results.hotels.push(h);
      }
    }
  });
  
  // 搜索餐厅
  tripstarData.restaurants.forEach(r => {
    if (r.name.includes(keyword) || r.specialty.includes(keyword)) {
      if (!city || r.city.includes(city)) {
        results.restaurants.push(r);
      }
    }
  });
  
  // 搜索路线
  tripstarData.routes.forEach(r => {
    if (r.name.includes(keyword) || r.highlights.includes(keyword)) {
      if (!city || r.city.includes(city)) {
        results.routes.push(r);
      }
    }
  });
  
  res.json({
    code: 0,
    message: 'success',
    data: {
      keyword,
      total: results.attractions.length + results.hotels.length + 
             results.restaurants.length + results.routes.length,
      ...results
    }
  });
});

// ============ 统计API ============

/**
 * GET /api/tripstar/stats
 * 获取数据统计
 */
router.get('/stats', (req, res) => {
  res.json({
    code: 0,
    message: 'success',
    data: {
      attractions: tripstarData.attractions.length,
      hotels: tripstarData.hotels.length,
      restaurants: tripstarData.restaurants.length,
      routes: tripstarData.routes.length,
      user_questions: tripstarData.user_questions.length,
      flow_data: tripstarData.flow_data.length,
      total: tripstarData.attractions.length + tripstarData.hotels.length + 
             tripstarData.restaurants.length + tripstarData.routes.length +
             tripstarData.user_questions.length + tripstarData.flow_data.length
    }
  });
});

module.exports = router;
