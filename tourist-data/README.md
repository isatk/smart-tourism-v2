# TripStar 模拟数据

> 100+条模拟数据，用于TripStar AI旅行规划模块开发和测试

---

## 数据概览

| 数据类型 | 数量 | 说明 |
|----------|------|------|
| 景点 | 25条 | 覆盖热门旅游城市 |
| 酒店 | 20家 | 五星/特色/民宿 |
| 餐厅 | 15家 | 各地特色美食 |
| 旅游路线 | 15条 | 1-10日游 |
| 用户问答 | 15条 | 常见旅行问题 |
| 客流数据 | 7天 | 模拟客流统计 |
| **总计** | **100+条** | |

---

## 文件说明

| 文件 | 说明 |
|------|------|
| `tripstar_mock_data.json` | 所有模拟数据(JSON格式) |
| `tripstar_api.js` | 数据API接口 |

---

## API接口

### 1. 获取景点列表
```
GET /api/tripstar/attractions
```
参数:
- `city` - 城市筛选
- `type` - 类型筛选
- `keyword` - 关键词搜索
- `page` - 页码
- `limit` - 每页数量

示例:
```bash
curl "http://localhost:3000/api/tripstar/attractions?city=北京"
```

### 2. 获取景点详情
```
GET /api/tripstar/attractions/:id
```

### 3. 获取酒店列表
```
GET /api/tripstar/hotels
```

### 4. 获取餐厅列表
```
GET /api/tripstar/restaurants
```

### 5. 获取旅游路线
```
GET /api/tripstar/routes
```

### 6. 获取客流数据
```
GET /api/tripstar/flow
```

### 7. 统一搜索
```
GET /api/tripstar/search?keyword=故宫
```

### 8. 数据统计
```
GET /api/tripstar/stats
```

---

## 景点数据示例

```json
{
  "id": 1,
  "name": "故宫",
  "city": "北京",
  "type": "景区",
  "rating": 4.8,
  "price": 60,
  "open_time": "08:30-17:00",
  "suggested_duration": 4,
  "tags": "历史,文化,必打卡"
}
```

---

## 酒店数据示例

```json
{
  "id": 1,
  "name": "北京饭店",
  "city": "北京",
  "type": "五星",
  "rating": 4.7,
  "price": 880,
  "breakfast": true,
  "pool": true
}
```

---

## 路线数据示例

```json
{
  "id": 1,
  "name": "北京3日经典游",
  "city": "北京",
  "days": 3,
  "difficulty": "轻松",
  "price": 1200,
  "highlights": "故宫,长城,颐和园,天坛"
}
```

---

## 扩展数据

如需更多数据，可修改 `tripstar_mock_data.json` 文件，或从以下来源获取：

- 高德地图 POI数据
- 携程/去哪儿 景点API
- 马蜂窝 旅游攻略

---

_Last updated: 2026-04-01_
