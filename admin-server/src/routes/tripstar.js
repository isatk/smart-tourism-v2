/**
 * AI旅行规划API - Node.js实现
 * 基于TripStar多Agent协作架构
 */

const express = require('express');
const router = express.Router();

// ============ Agent配置 ============

const AGENTS = {
  attraction: {
    name: '景点搜索专家',
    prompt: '你是景点搜索专家，根据城市和用户偏好搜索合适的景点。',
    tools: ['amap_maps_text_search']
  },
  weather: {
    name: '天气查询专家',
    prompt: '你是天气查询专家，查询指定城市的天气信息。',
    tools: ['amap_maps_weather']
  },
  hotel: {
    name: '酒店推荐专家',
    prompt: '你是酒店推荐专家，根据城市和景点位置推荐合适的酒店。',
    tools: ['amap_maps_text_search']
  },
  planner: {
    name: '行程规划专家',
    prompt: '你是行程规划专家，根据景点信息和天气信息生成详细的旅行计划。',
    tools: []
  }
};

// ============ 工具函数 ============

/**
 * 高德地图POI搜索
 */
async function amapTextSearch(keywords, city) {
  const API_KEY = process.env.AMAP_KEY;
  const url = `https://restapi.amap.com/v3/place/text?keywords=${keywords}&city=${city}&key=${API_KEY}&offset=10`;
  
  const response = await fetch(url);
  const data = await response.json();
  
  if (data.status === '1' && data.pois) {
    return data.pois.map(poi => ({
      name: poi.name,
      address: poi.address,
      location: poi.location,
      type: poi.type,
      rating: poi.biz_ext?.rating || '4.0'
    }));
  }
  return [];
}

/**
 * 高德地图天气查询
 */
async function amapWeather(city) {
  const API_KEY = process.env.AMAP_KEY;
  const url = `https://restapi.amap.com/v3/weather/weatherInfo?city=${city}&key=${API_KEY}`;
  
  const response = await fetch(url);
  const data = await response.json();
  
  if (data.status === '1' && data.lives) {
    const live = data.lives[0];
    return {
      city: live.city,
      weather: live.weather,
      temperature: live.temperature,
      wind: live.winddirection + live.windpower,
      humidity: live.humidity
    };
  }
  return null;
}

// ============ 核心规划逻辑 ============

/**
 * 多Agent协作生成行程
 */
async function generateTripPlan(userQuery, preferences) {
  const { city, days, travelers, budget, startDate } = preferences;
  
  console.log(`[TripPlanner] 开始生成行程: ${city}, ${days}天`);
  
  // Step 1: Agent1 - 搜索景点
  console.log('[AttractionAgent] 搜索景点...');
  const attractions = await amapTextSearch('景点', city);
  const selectedAttractions = attractions.slice(0, 5); // 取前5个
  
  // Step 2: Agent2 - 查询天气
  console.log('[WeatherAgent] 查询天气...');
  const weather = await amapWeather(city);
  
  // Step 3: Agent3 - 推荐酒店
  console.log('[HotelAgent] 推荐酒店...');
  const hotels = await amapTextSearch('酒店', city);
  const selectedHotel = hotels.find(h => h.rating >= '4.5') || hotels[0];
  
  // Step 4: Agent4 - 生成行程
  console.log('[PlannerAgent] 生成行程...');
  const tripPlan = generateItinerary(selectedAttractions, hotels, weather, preferences);
  
  return {
    success: true,
    city,
    days,
    startDate,
    weather,
    attractions: selectedAttractions,
    hotel: selectedHotel,
    itinerary: tripPlan,
    budget: calculateBudget(tripPlan, preferences)
  };
}

/**
 * 生成行程安排
 */
function generateItinerary(attractions, hotels, weather, preferences) {
  const { days, travelers } = preferences;
  const itinerary = [];
  
  for (let day = 1; day <= days; day++) {
    const dayPlan = {
      day,
      date: addDays(preferences.startDate, day - 1),
      morning: {
        activity: attractions[(day - 1) % attractions.length].name,
        duration: '3小时',
        tips: '建议提前购票'
      },
      lunch: {
        restaurant: '当地特色餐厅',
        budget: 50 * travelers
      },
      afternoon: {
        activity: attractions[(day) % attractions.length].name,
        duration: '3小时'
      },
      evening: {
        activity: day === days ? '返程' : '自由活动',
        accommodation: day < days ? hotels[0].name : null
      }
    };
    itinerary.push(dayPlan);
  }
  
  return itinerary;
}

/**
 * 计算预算
 */
function calculateBudget(itinerary, preferences) {
  const { days, travelers } = preferences;
  const ticketPerDay = 200 * travelers;
  const mealPerDay = 150 * travelers;
  const hotelPerNight = 400;
  
  return {
    ticket: ticketPerDay * days,
    meal: mealPerDay * days,
    hotel: hotelPerNight * (days - 1),
    traffic: 500 * travelers,
    total: (ticketPerDay * days) + (mealPerDay * days) + (hotelPerNight * (days - 1)) + (500 * travelers)
  };
}

/**
 * 日期加天数
 */
function addDays(dateStr, days) {
  const date = new Date(dateStr);
  date.setDate(date.getDate() + days);
  return date.toISOString().split('T')[0];
}

// ============ API路由 ============

/**
 * POST /api/tripstar/generate
 * 生成AI旅行行程
 */
router.post('/generate', async (req, res) => {
  try {
    const { query, city, days, travelers, budget, startDate } = req.body;
    
    if (!city || !days) {
      return res.status(400).json({
        code: 4001,
        message: '缺少必填参数: city, days'
      });
    }
    
    const result = await generateTripPlan(query, {
      city,
      days: parseInt(days),
      travelers: parseInt(travelers) || 2,
      budget: budget || '适中',
      startDate: startDate || new Date().toISOString().split('T')[0]
    });
    
    res.json({
      code: 0,
      message: 'success',
      data: result
    });
    
  } catch (error) {
    console.error('[TripPlanner] Error:', error);
    res.status(500).json({
      code: 5000,
      message: '系统异常',
      error: error.message
    });
  }
});

/**
 * GET /api/tripstar/attractions
 * 搜索景点
 */
router.get('/attractions', async (req, res) => {
  try {
    const { keywords, city } = req.query;
    
    if (!keywords || !city) {
      return res.status(400).json({
        code: 4001,
        message: '缺少参数: keywords, city'
      });
    }
    
    const attractions = await amapTextSearch(keywords, city);
    
    res.json({
      code: 0,
      message: 'success',
      data: attractions
    });
    
  } catch (error) {
    res.status(500).json({
      code: 5000,
      message: '系统异常'
    });
  }
});

/**
 * GET /api/tripstar/weather
 * 查询天气
 */
router.get('/weather', async (req, res) => {
  try {
    const { city } = req.query;
    
    if (!city) {
      return res.status(400).json({
        code: 4001,
        message: '缺少参数: city'
      });
    }
    
    const weather = await amapWeather(city);
    
    res.json({
      code: 0,
      message: 'success',
      data: weather
    });
    
  } catch (error) {
    res.status(500).json({
      code: 5000,
      message: '系统异常'
    });
  }
});

module.exports = router;
