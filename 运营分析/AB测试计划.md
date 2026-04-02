# A/B测试计划

**项目：智慧旅游综合服务平台**
**版本：V1.0**
**制定时间：2026-04-02**

---

## 一、测试策略总览

### 1.1 测试矩阵

| 序号 | 测试场景 | 变体数 | 流量占比 | 测试周期 | 优先级 |
|------|---------|--------|---------|---------|--------|
| 1 | 首页布局测试 | 3 | 10%+10%+80% | 2周 | P0 |
| 2 | 推荐算法测试 | 3 | 15%+15%+70% | 3周 | P0 |
| 3 | 定价策略测试 | 2 | 20%+80% | 4周 | P1 |
| 4 | 按钮颜色测试 | 3 | 10%+10%+80% | 1周 | P1 |
| 5 | 搜索排序测试 | 3 | 15%+15%+70% | 2周 | P1 |
| 6 | 详情页布局 | 2 | 30%+70% | 2周 | P2 |
| 7 | 优惠券展示 | 3 | 10%+10%+80% | 2周 | P2 |
| 8 | 支付流程优化 | 2 | 20%+80% | 3周 | P1 |

**总计：8个测试场景，21个变体**

---

## 二、详细测试方案

### 2.1 测试1：首页布局测试

#### 背景
当前首页布局用户点击率偏低，需要测试更优的布局方案

#### 变体设计

| 变体 | 名称 | 描述 | 流量占比 |
|------|------|------|---------|
| A | 现有布局 | 保持当前布局 | 80% |
| B | 卡片式布局 | 大卡片+热门推荐 | 10% |
| C | 列表式布局 | 紧凑列表+筛选 | 10% |

#### 核心指标
- **主指标**：点击率(CTR) ↑10%
- **次指标**：页面停留时长、跳转率

#### 配置示例 (`ab-test-home-layout.json`)
```json
{
  "test_id": "home_layout_001",
  "test_name": "首页布局测试",
  "test_type": "layout",
  "variants": [
    {
      "id": "A",
      "name": "现有布局",
      "traffic": 80,
      "config": {
        "layout_type": "grid",
        "show_banner": true,
        "show_hot": true
      }
    },
    {
      "id": "B", 
      "name": "卡片式布局",
      "traffic": 10,
      "config": {
        "layout_type": "card",
        "card_size": "large",
        "show_banner": true
      }
    },
    {
      "id": "C",
      "name": "列表式布局", 
      "traffic": 10,
      "config": {
        "layout_type": "list",
        "compact": true,
        "show_filter": true
      }
    }
  ],
  "start_date": "2026-04-07",
  "end_date": "2026-04-21",
  "min_sample_size": 1000,
  "target_metric": {
    "primary": "ctr",
    "threshold": 0.10,
    "direction": "increase"
  }
}
```

---

### 2.2 测试2：推荐算法测试

#### 背景
提升个性化推荐效果，提高转化率

#### 变体设计

| 变体 | 名称 | 描述 | 流量占比 |
|------|------|------|---------|
| A | 热门推荐 | 基于销量和评分的热门推荐 | 15% |
| B | 历史推荐 | 基于用户浏览和购买历史 | 15% |
| C | 混合推荐 | 热门+历史+场景混合 | 70% |

#### 核心指标
- **主指标**：转化率(CVR) ↑15%
- **次指标**：客单价、加购率

#### 配置示例 (`ab-test-recommend.json`)
```json
{
  "test_id": "recommend_001",
  "test_name": "推荐算法测试",
  "test_type": "algorithm",
  "variants": [
    {
      "id": "A",
      "name": "热门推荐",
      "traffic": 15,
      "config": {
        "algo_type": "popular",
        "weight_sales": 0.6,
        "weight_rating": 0.4,
        "rec_count": 6
      }
    },
    {
      "id": "B",
      "name": "历史推荐",
      "traffic": 15,
      "config": {
        "algo_type": "personal",
        "based_on": "browse_history",
        "rec_count": 6
      }
    },
    {
      "id": "C",
      "name": "混合推荐",
      "traffic": 70,
      "config": {
        "algo_type": "hybrid",
        "weight_popular": 0.3,
        "weight_personal": 0.4,
        "weight_context": 0.3,
        "rec_count": 6
      }
    }
  ],
  "start_date": "2026-04-07",
  "end_date": "2026-04-28",
  "min_sample_size": 2000,
  "target_metric": {
    "primary": "cvr",
    "threshold": 0.15,
    "direction": "increase"
  }
}
```

---

### 2.3 测试3：定价策略测试

#### 背景
测试动态定价对GMV的影响

#### 变体设计

| 变体 | 名称 | 描述 | 流量占比 |
|------|------|------|---------|
| A | 固定价格 | 保持当前定价 | 80% |
| B | 动态定价 | 根据时段/库存自动调价 | 20% |

#### 核心指标
- **主指标**：GMV ↑10%
- **次指标**：订单量、客单价、转化率

#### 配置示例 (`ab-test-pricing.json`)
```json
{
  "test_id": "pricing_001",
  "test_name": "定价策略测试",
  "test_type": "pricing",
  "variants": [
    {
      "id": "A",
      "name": "固定价格",
      "traffic": 80,
      "config": {
        "pricing_type": "fixed",
        "discount": false
      }
    },
    {
      "id": "B",
      "name": "动态定价",
      "traffic": 20,
      "config": {
        "pricing_type": "dynamic",
        "rules": {
          "peak_hours": {
            "time_range": "10:00-14:00",
            "markup": 1.15
          },
          "off_peak": {
            "time_range": "14:00-18:00", 
            "markup": 0.95
          },
          "low_stock": {
            "threshold": 20,
            "markup": 1.10
          },
          "early_bird": {
            "days_before": 7,
            "discount": 0.85
          }
        }
      }
    }
  ],
  "start_date": "2026-04-07",
  "end_date": "2026-05-05",
  "min_sample_size": 3000,
  "target_metric": {
    "primary": "gmv",
    "threshold": 0.10,
    "direction": "increase"
  }
}
```

---

### 2.4 测试4：按钮颜色测试

#### 背景
优化CTA按钮样式提升点击率

#### 变体设计

| 变体 | 名称 | 颜色 | 流量占比 |
|------|------|------|---------|
| A | 保持现状 | #07C160(绿色) | 80% |
| B | 橙色方案 | #FF6B00 | 10% |
| C | 蓝色方案 | #1677FF | 10% |

#### 配置示例 (`ab-test-button-color.json`)
```json
{
  "test_id": "button_color_001",
  "test_name": "按钮颜色测试",
  "test_type": "ui_element",
  "variants": [
    {
      "id": "A",
      "name": "绿色按钮",
      "traffic": 80,
      "config": {
        "primary_color": "#07C160",
        "cta_text": "立即预订"
      }
    },
    {
      "id": "B",
      "name": "橙色按钮",
      "traffic": 10,
      "config": {
        "primary_color": "#FF6B00",
        "cta_text": "立即预订"
      }
    },
    {
      "id": "C",
      "name": "蓝色按钮",
      "traffic": 10,
      "config": {
        "primary_color": "#1677FF",
        "cta_text": "立即预订"
      }
    }
  ],
  "start_date": "2026-04-07",
  "end_date": "2026-04-14",
  "min_sample_size": 1000,
  "target_metric": {
    "primary": "ctr",
    "threshold": 0.08,
    "direction": "increase"
  }
}
```

---

### 2.5 测试5：搜索排序测试

#### 背景
优化搜索结果排序提升转化

#### 变体设计

| 变体 | 名称 | 排序规则 | 流量占比 |
|------|------|---------|---------|
| A | 销量优先 | 销量×0.5+评分×0.5 | 15% |
| B | 评分优先 | 评分×0.7+销量×0.3 | 15% |
| C | 综合排序 | 评分×0.4+销量×0.3+距离×0.3 | 70% |

#### 配置示例 (`ab-test-search-sort.json`)
```json
{
  "test_id": "search_sort_001",
  "test_name": "搜索排序测试",
  "test_type": "search",
  "variants": [
    {
      "id": "A",
      "name": "销量优先",
      "traffic": 15,
      "config": {
        "sort_by": "sales_rating",
        "weight_sales": 0.5,
        "weight_rating": 0.5
      }
    },
    {
      "id": "B",
      "name": "评分优先",
      "traffic": 15,
      "config": {
        "sort_by": "rating_sales",
        "weight_rating": 0.7,
        "weight_sales": 0.3
      }
    },
    {
      "id": "C",
      "name": "综合排序",
      "traffic": 70,
      "config": {
        "sort_by": "hybrid",
        "weight_rating": 0.4,
        "weight_sales": 0.3,
        "weight_distance": 0.3
      }
    }
  ],
  "start_date": "2026-04-07",
  "end_date": "2026-04-21",
  "min_sample_size": 1500,
  "target_metric": {
    "primary": "cvr",
    "threshold": 0.10,
    "direction": "increase"
  }
}
```

---

### 2.6 测试6：详情页布局

#### 背景
优化产品详情页布局提升转化

#### 变体设计

| 变体 | 名称 | 描述 | 流量占比 |
|------|------|------|---------|
| A | 现有布局 | 图+文左右布局 | 70% |
| B | 新布局 | 图上下+信息卡片 | 30% |

---

### 2.7 测试7：优惠券展示

#### 背景
优化优惠券展示位置和样式

#### 变体设计

| 变体 | 名称 | 描述 | 流量占比 |
|------|------|------|---------|
| A | 顶部横幅 | 顶部固定横幅 | 80% |
| B | 悬浮按钮 | 右下角悬浮领取 | 10% |
| C | 智能弹窗 | 首次进入弹窗 | 10% |

---

### 2.8 测试8：支付流程优化

#### 背景
简化支付流程减少流失

#### 变体设计

| 变体 | 名称 | 描述 | 流量占比 |
|------|------|------|---------|
| A | 当前流程 | 5步支付 | 80% |
| B | 简化流程 | 3步支付 | 20% |

---

## 三、测试执行规范

### 3.1 流量分配规则
```
1. 流量需均匀分配到各变体
2. 禁止在测试期间人为干预流量
3. 新用户优先进入测试
4. 老用户保持变体一致性
```

### 3.2 样本要求
- 每个变体最小样本：1000 UV
- 统计显著性要求：95%置信度
- 测试周期：至少覆盖一个完整周期(周)

### 3.3 停止条件
- 达到目标提升且统计显著 → 上线获胜变体
- 出现负向指标且统计显著 → 下线当前变体
- 测试超过4周未达标 → 评审后决策

---

## 四、数据埋点要求

### 4.1 必需埋点
```javascript
// A/B测试埋点
ab:experiment_view {
  test_id: String,
  variant_id: String,
  user_id: String,
  timestamp: Number,
  page: String
}

ab:experiment_click {
  test_id: String,
  variant_id: String,
  element_id: String,
  user_id: String,
  timestamp: Number
}

ab:experiment_conversion {
  test_id: String,
  variant_id: String,
  order_id: String,
  amount: Number,
  user_id: String,
  timestamp: Number
}
```

---

## 五、配置部署

### 5.1 部署路径
```
/data/analytics/ab-test/
├── configs/
│   ├── ab-test-home-layout.json
│   ├── ab-test-recommend.json
│   ├── ab-test-pricing.json
│   ├── ab-test-button-color.json
│   ├── ab-test-search-sort.json
│   ├── ab-test-detail-layout.json
│   ├── ab-test-coupon-display.json
│   └── ab-test-payment-flow.json
└── results/
    └── weekly-report.md
```

### 5.2 部署命令
```bash
# 创建配置目录
ssh root@192.168.1.5 "mkdir -p /data/analytics/ab-test/configs /data/analytics/ab-test/results"

# 上传配置文件
scp *.json root@192.168.1.5:/data/analytics/ab-test/configs/
```

---

*文档版本：V1.0*
*最后更新：2026-04-02*
