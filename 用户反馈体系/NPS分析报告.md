# NPS 分析报告

## 智慧旅游综合服务平台 · 用户反馈闭环管理体系

**文档版本**: v1.0  
**创建日期**: 2026-04-02  
**适用范围**: 192.168.1.5 服务器 / weiqing 数据库

---

## 目录

1. [NPS简介](#1-nps简介)
2. [NPS计算方法](#2-nps计算方法)
3. [SQL分析脚本](#3-sql分析脚本)
4. [NPS解读与行动](#4-nps解读与行动)
5. [历史数据追踪](#5-历史数据追踪)

---

## 1. NPS简介

### 什么是NPS

NPS（Net Promoter Score）净推荐值，是衡量用户忠诚度的核心指标。

### NPS分值范围

```
-100 ─────────────────────────────────────── +100
  │                                           │
  │                                           │
贬损者 ◀─────────────▶│◀─────────────▶ 推荐者
  │                   │                │
  │                   │                │
  0-6分              7-8分           9-10分
  贬损者             被动者          推荐者
```

### 行业基准

| 行业 | 平均NPS | 优秀NPS | 卓越NPS |
|------|---------|---------|---------|
| SaaS | 30-40 | 50+ | 70+ |
| 电商 | 25-35 | 45+ | 60+ |
| 旅游 | 20-30 | 40+ | 55+ |
| 金融 | 15-25 | 35+ | 50+ |

---

## 2. NPS计算方法

### 公式

```
NPS = (推荐者数量 / 总样本数) × 100 - (贬损者数量 / 总样本数) × 100
```

### 简化公式

```
NPS = 推荐者占比 - 贬损者占比
```

### 示例

```
样本数: 100
推荐者(9-10分): 40人
被动者(7-8分): 35人
贬损者(0-6分): 25人

NPS = (40/100) × 100 - (25/100) × 100
NPS = 40 - 25
NPS = 15
```

---

## 3. SQL分析脚本

### 3.1 基础NPS计算

**脚本**: `nps-analysis.sh`

```sql
-- 整体NPS得分
SELECT 
  COUNT(*) as total_responses,
  SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) as promoters,
  SUM(CASE WHEN score >= 7 AND score <= 8 THEN 1 ELSE 0 END) as passives,
  SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) as detractors,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score,
  ROUND(SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as promoter_rate,
  ROUND(SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as detractor_rate
FROM feedback_satisfaction
WHERE score IS NOT NULL;
```

### 3.2 用户类型分布

```sql
-- 推荐者/被动者/贬损者分布
SELECT 
  CASE 
    WHEN score >= 9 THEN '推荐者(Promoters)'
    WHEN score >= 7 THEN '被动者(Passives)'
    ELSE '贬损者(Detractors)'
  END as user_type,
  COUNT(*) as count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage
FROM feedback_satisfaction
WHERE score IS NOT NULL
GROUP BY user_type;
```

### 3.3 月度NPS趋势

```sql
-- NPS月度趋势
SELECT 
  DATE_FORMAT(created_at, '%Y-%m') as month,
  COUNT(*) as total,
  SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) as promoters,
  SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) as detractors,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;
```

### 3.4 按功能模块的NPS

```sql
-- 各功能模块NPS
SELECT 
  feature_module,
  COUNT(*) as responses,
  SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) as promoters,
  SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) as detractors,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score,
  ROUND(AVG(score), 2) as avg_score
FROM feedback_satisfaction
WHERE score IS NOT NULL
  AND created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY feature_module
ORDER BY nps_score ASC;
```

### 3.5 用户群体NPS对比

```sql
-- 新用户 vs 老用户 NPS
SELECT 
  CASE 
    WHEN注册时长 < 30 THEN '新用户(<30天)'
    WHEN注册时长 < 90 THEN '成长用户(30-90天)'
    ELSE '成熟用户(>90天)'
  END as user_segment,
  COUNT(*) as responses,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score
FROM (
  SELECT 
    s.score,
    DATEDIFF(s.created_at, u.created_at) as 注册时长
  FROM feedback_satisfaction s
  JOIN users u ON s.user_id = u.id
  WHERE s.score IS NOT NULL
) t
GROUP BY user_segment;
```

---

## 4. NPS解读与行动

### NPS等级与策略

| NPS分数 | 等级 | 策略 | 行动 |
|---------|------|------|------|
| 70+ | 卓越 | 保持领先 | 深度挖掘推荐动机 |
| 50-69 | 优秀 | 持续优化 | 关注边缘用户转化 |
| 30-49 | 良好 | 改进提升 | 重点改进贬损原因 |
| 0-29 | 一般 | 大幅改进 | 系统性诊断问题 |
| -100-0 | 危险 | 紧急修复 | 全面复盘产品体验 |

### 各用户类型的行动策略

#### 推荐者（9-10分）

```
特征:
- 高度满意
- 愿意向他人推荐
- 复购意愿强

策略:
1. 邀请评价
2. 会员激励
3. 推荐奖励
4. 早期试用邀请

触达方式:
- 短信/推送邀请评价
- 推荐码奖励
- 优先体验新功能
```

#### 被动者（7-8分）

```
特征:
- 基本满意
- 无强烈推荐意愿
- 容易被竞品吸引

策略:
1. 挖掘不满因素
2. 提供超预期体验
3. 个性化推荐
4. 提升转化激励

触达方式:
- NPS问卷跟进
- 使用体验回访
- 个性化优惠
```

#### 贬损者（0-6分）

```
特征:
- 不满意
- 可能向他人负面传播
- 流失风险高

策略:
1. 紧急回访
2. 问题快速解决
3. 补偿/安抚
4. 收集改进建议

触达方式:
- 24h内回访
- 专人跟进
- 优先处理问题
```

---

## 5. 历史数据追踪

### NPS趋势模板

```markdown
## NPS月度追踪表

| 月份 | 样本数 | 推荐者 | 被动者 | 贬损者 | NPS | 环比变化 |
|------|--------|--------|--------|--------|-----|----------|
| 2026-01 | XXX | XX% | XX% | XX% | XX | - |
| 2026-02 | XXX | XX% | XX% | XX% | XX | +X |
| 2026-03 | XXX | XX% | XX% | XX% | XX | +X |
```

### 关键节点标注

| 日期 | 事件 | NPS变化 | 说明 |
|------|------|---------|------|
| 2026-01-15 | v1.5.0发布 | +5 | 新功能受欢迎 |
| 2026-02-20 | 春节活动 | -3 | 订单问题增多 |
| 2026-03-01 | 支付优化 | +8 | 重点改进生效 |

---

## NPS改进目标

| 阶段 | 时间 | 目标NPS | 关键行动 |
|------|------|---------|----------|
| 现状 | 2026-Q1 | TBD | 数据收集 |
| 短期 | 2026-Q2 | 30+ | 处理TOP贬损问题 |
| 中期 | 2026-Q3 | 40+ | 核心体验优化 |
| 长期 | 2026-Q4 | 50+ | 全面体验升级 |

---

## 相关脚本清单

| 脚本 | 功能 | 执行频率 |
|------|------|----------|
| nps-analysis.sh | NPS综合分析 | 每日 |

---

*文档结束*
