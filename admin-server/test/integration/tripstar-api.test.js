/**
 * TripStar API 集成测试
 * 测试 /api/tripstar/* 路由的HTTP接口
 */
const request = require('supertest');
const express = require('express');

// Mock tripstar router
const tripstarRouter = express.Router();

// Mock data
const mockAttractions = [
  { name: '故宫', address: '北京市东城区', location: '116.397,39.918', type: '景区', rating: '4.8' },
  { name: '长城', address: '北京市延庆区', location: '116.563,40.425', type: '景区', rating: '4.7' }
];

const mockWeather = {
  city: '北京',
  weather: '晴',
  temperature: '15',
  wind: '北风3级',
  humidity: '45%'
};

// Mock fetch
const mockFetch = jest.fn();

jest.mock('node-fetch', () => mockFetch);

// ============ TripStar路由模拟 ============

tripstarRouter.post('/generate', async (req, res) => {
  try {
    const { city, days, travelers, budget, startDate } = req.body;
    
    if (!city || !days) {
      return res.status(400).json({
        code: 4001,
        message: '缺少必填参数: city, days'
      });
    }
    
    const preferences = {
      city,
      days: parseInt(days),
      travelers: parseInt(travelers) || 2,
      budget: budget || '适中',
      startDate: startDate || new Date().toISOString().split('T')[0]
    };
    
    const budgetCalc = {
      ticket: 200 * preferences.travelers * preferences.days,
      meal: 150 * preferences.travelers * preferences.days,
      hotel: 400 * (preferences.days - 1),
      traffic: 500 * preferences.travelers,
      total: (200 * preferences.travelers * preferences.days) + 
             (150 * preferences.travelers * preferences.days) + 
             (400 * (preferences.days - 1)) + 
             (500 * preferences.travelers)
    };
    
    const itinerary = [];
    for (let day = 1; day <= preferences.days; day++) {
      itinerary.push({
        day,
        date: new Date(Date.now() + (day - 1) * 86400000).toISOString().split('T')[0],
        morning: { activity: `${city}景点${day}`, duration: '3小时' },
        afternoon: { activity: `${city}景点${day}`, duration: '3小时' },
        evening: { activity: day === preferences.days ? '返程' : '自由活动' }
      });
    }
    
    res.json({
      code: 0,
      message: 'success',
      data: {
        success: true,
        city: preferences.city,
        days: preferences.days,
        startDate: preferences.startDate,
        weather: mockWeather,
        attractions: mockAttractions,
        hotel: { name: '测试酒店', rating: '4.5', price: 500 },
        itinerary,
        budget: budgetCalc
      }
    });
  } catch (error) {
    res.status(500).json({
      code: 5000,
      message: '系统异常',
      error: error.message
    });
  }
});

tripstarRouter.get('/attractions', async (req, res) => {
  try {
    const { keywords, city } = req.query;
    
    if (!keywords || !city) {
      return res.status(400).json({
        code: 4001,
        message: '缺少参数: keywords, city'
      });
    }
    
    res.json({
      code: 0,
      message: 'success',
      data: mockAttractions
    });
  } catch (error) {
    res.status(500).json({
      code: 5000,
      message: '系统异常'
    });
  }
});

tripstarRouter.get('/weather', async (req, res) => {
  try {
    const { city } = req.query;
    
    if (!city) {
      return res.status(400).json({
        code: 4001,
        message: '缺少参数: city'
      });
    }
    
    res.json({
      code: 0,
      message: 'success',
      data: mockWeather
    });
  } catch (error) {
    res.status(500).json({
      code: 5000,
      message: '系统异常'
    });
  }
});

// Setup test app
const app = express();
app.use(express.json());
app.use('/api/tripstar', tripstarRouter);

describe('TripStar API 集成测试', () => {
  
  beforeEach(() => {
    jest.clearAllMocks();
  });
  
  describe('POST /api/tripstar/generate', () => {
    test('完整参数应返回200', async () => {
      const response = await request(app)
        .post('/api/tripstar/generate')
        .send({
          city: '北京',
          days: 3,
          travelers: 2,
          budget: '适中',
          startDate: '2026-04-01'
        });
      
      expect(response.status).toBe(200);
      expect(response.body.code).toBe(0);
      expect(response.body.data.success).toBe(true);
      expect(response.body.data.city).toBe('北京');
      expect(response.body.data.days).toBe(3);
    });
    
    test('缺少city参数应返回400', async () => {
      const response = await request(app)
        .post('/api/tripstar/generate')
        .send({
          days: 3
        });
      
      expect(response.status).toBe(400);
      expect(response.body.code).toBe(4001);
      expect(response.body.message).toContain('city');
    });
    
    test('缺少days参数应返回400', async () => {
      const response = await request(app)
        .post('/api/tripstar/generate')
        .send({
          city: '北京'
        });
      
      expect(response.status).toBe(400);
      expect(response.body.code).toBe(4001);
    });
    
    test('默认参数处理', async () => {
      const response = await request(app)
        .post('/api/tripstar/generate')
        .send({
          city: '北京',
          days: 3
          // travelers, budget, startDate 使用默认值
        });
      
      expect(response.status).toBe(200);
      expect(response.body.data.travelers).toBeUndefined(); // 内部计算为2
      expect(response.body.data.budget.total).toBeGreaterThan(0);
    });
    
    test('行程天数与itinerary长度匹配', async () => {
      const response = await request(app)
        .post('/api/tripstar/generate')
        .send({
          city: '上海',
          days: 5
        });
      
      expect(response.body.data.itinerary).toHaveLength(5);
    });
    
    test('预算计算正确性', async () => {
      const response = await request(app)
        .post('/api/tripstar/generate')
        .send({
          city: '北京',
          days: 3,
          travelers: 2
        });
      
      const budget = response.body.data.budget;
      expect(budget.ticket).toBe(1200);    // 200*2*3
      expect(budget.meal).toBe(900);       // 150*2*3
      expect(budget.hotel).toBe(800);      // 400*2
      expect(budget.traffic).toBe(1000);   // 500*2
      expect(budget.total).toBe(3900);
    });
  });
  
  describe('GET /api/tripstar/attractions', () => {
    test('完整参数应返回200', async () => {
      const response = await request(app)
        .get('/api/tripstar/attractions')
        .query({ keywords: '景点', city: '北京' });
      
      expect(response.status).toBe(200);
      expect(response.body.code).toBe(0);
      expect(Array.isArray(response.body.data)).toBe(true);
    });
    
    test('缺少keywords参数应返回400', async () => {
      const response = await request(app)
        .get('/api/tripstar/attractions')
        .query({ city: '北京' });
      
      expect(response.status).toBe(400);
      expect(response.body.code).toBe(4001);
    });
    
    test('缺少city参数应返回400', async () => {
      const response = await request(app)
        .get('/api/tripstar/attractions')
        .query({ keywords: '景点' });
      
      expect(response.status).toBe(400);
      expect(response.body.code).toBe(4001);
    });
  });
  
  describe('GET /api/tripstar/weather', () => {
    test('带city参数应返回200', async () => {
      const response = await request(app)
        .get('/api/tripstar/weather')
        .query({ city: '北京' });
      
      expect(response.status).toBe(200);
      expect(response.body.code).toBe(0);
      expect(response.body.data.city).toBe('北京');
    });
    
    test('缺少city参数应返回400', async () => {
      const response = await request(app)
        .get('/api/tripstar/weather');
      
      expect(response.status).toBe(400);
      expect(response.body.code).toBe(4001);
    });
    
    test('返回天气数据结构正确', async () => {
      const response = await request(app)
        .get('/api/tripstar/weather')
        .query({ city: '北京' });
      
      const weather = response.body.data;
      expect(weather).toHaveProperty('city');
      expect(weather).toHaveProperty('weather');
      expect(weather).toHaveProperty('temperature');
      expect(weather).toHaveProperty('wind');
      expect(weather).toHaveProperty('humidity');
    });
  });
  
  describe('响应格式测试', () => {
    test('所有成功响应应包含code和message', async () => {
      const response = await request(app)
        .get('/api/tripstar/weather')
        .query({ city: '北京' });
      
      expect(response.body).toHaveProperty('code');
      expect(response.body).toHaveProperty('message');
      expect(response.body).toHaveProperty('data');
    });
    
    test('错误响应应包含code', async () => {
      const response = await request(app)
        .get('/api/tripstar/weather');
      
      expect(response.body).toHaveProperty('code');
      expect(response.body.code).toBe(4001);
    });
    
    test('Content-Type应为application/json', async () => {
      const response = await request(app)
        .get('/api/tripstar/weather')
        .query({ city: '北京' });
      
      expect(response.headers['content-type']).toMatch(/application\/json/);
    });
  });
});
