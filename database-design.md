# 智慧旅游App - 数据库设计文档

## 数据库概述

本文档描述智慧旅游App及其管理后台的数据库表结构设计。

## 数据模型

### 1. 用户表 (users)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| username | VARCHAR(50) | 用户名 |
| phone | VARCHAR(20) | 手机号 |
| email | VARCHAR(100) | 邮箱 |
| password | VARCHAR(255) | 密码（加密） |
| avatar | VARCHAR(255) | 头像URL |
| balance | DECIMAL(10,2) | 账户余额 |
| status | ENUM | 状态（active/disabled） |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### 2. 景点表 (attractions)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| name | VARCHAR(100) | 景点名称 |
| location | VARCHAR(255) | 地址 |
| latitude | DECIMAL(10,8) | 纬度 |
| longitude | DECIMAL(11,8) | 经度 |
| rating | DECIMAL(2,1) | 评分 |
| price | DECIMAL(10,2) | 门票价格 |
| open_time | VARCHAR(50) | 开放时间 |
| description | TEXT | 描述 |
| images | JSON | 图片列表 |
| tags | JSON | 标签 |
| status | ENUM | 状态（active/inactive） |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### 3. 酒店表 (hotels)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| name | VARCHAR(100) | 酒店名称 |
| location | VARCHAR(255) | 地址 |
| latitude | DECIMAL(10,8) | 纬度 |
| longitude | DECIMAL(11,8) | 经度 |
| star | INT | 星级（1-5） |
| price | DECIMAL(10,2) | 起价 |
| facilities | JSON | 设施服务 |
| description | TEXT | 描述 |
| images | JSON | 图片列表 |
| status | ENUM | 状态（active/inactive） |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### 4. 餐厅表 (restaurants)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| name | VARCHAR(100) | 餐厅名称 |
| cuisine | VARCHAR(50) | 菜系 |
| location | VARCHAR(255) | 地址 |
| latitude | DECIMAL(10,8) | 纬度 |
| longitude | DECIMAL(11,8) | 经度 |
| price | DECIMAL(10,2) | 人均价格 |
| open_time | VARCHAR(50) | 营业时间 |
| description | TEXT | 描述 |
| images | JSON | 图片列表 |
| dishes | JSON | 招牌菜品 |
| status | ENUM | 状态（active/inactive） |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### 5. 订单表 (orders)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| order_no | VARCHAR(50) | 订单号 |
| user_id | INT | 用户ID |
| type | ENUM | 类型（attraction/hotel/restaurant） |
| item_id | INT | 关联ID |
| item_name | VARCHAR(100) | 订单内容名称 |
| quantity | INT | 数量 |
| amount | DECIMAL(10,2) | 金额 |
| status | ENUM | 状态（pending/paid/used/refund） |
| visit_date | DATE | 游玩/入住日期 |
| contact_name | VARCHAR(50) | 联系人 |
| contact_phone | VARCHAR(20) | 联系电话 |
| remark | TEXT | 备注 |
| create_time | DATETIME | 创建时间 |
| pay_time | DATETIME | 支付时间 |
| update_time | DATETIME | 更新时间 |

### 6. 收藏表 (favorites)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| user_id | INT | 用户ID |
| type | ENUM | 类型（attraction/hotel/restaurant） |
| item_id | INT | 关联ID |
| create_time | DATETIME | 创建时间 |

### 7. 优惠券表 (coupons)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| name | VARCHAR(100) | 优惠券名称 |
| amount | DECIMAL(10,2) | 优惠金额 |
| condition | VARCHAR(50) | 使用条件 |
| type | ENUM | 适用范围（all/attraction/hotel/restaurant） |
| total | INT | 发放数量 |
| used | INT | 已使用数量 |
| start_time | DATETIME | 开始时间 |
| end_time | DATETIME | 结束时间 |
| status | ENUM | 状态（active/inactive） |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### 8. 用户优惠券表 (user_coupons)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| user_id | INT | 用户ID |
| coupon_id | INT | 优惠券ID |
| status | ENUM | 状态（unused/used/expired） |
| create_time | DATETIME | 领取时间 |
| use_time | DATETIME | 使用时间 |

### 9. 行程表 (trips)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| user_id | INT | 用户ID |
| name | VARCHAR(100) | 行程名称 |
| days | INT | 天数 |
| start_date | DATE | 开始日期 |
| end_date | DATE | 结束日期 |
| status | ENUM | 状态（planning/ongoing/completed） |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### 10. 行程明细表 (trip_items)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| trip_id | INT | 行程ID |
| day | INT | 第几天 |
| type | ENUM | 类型（attraction/hotel/restaurant） |
| item_id | INT | 关联ID |
| time | VARCHAR(20) | 时间安排 |
| duration | INT | 游玩时长（小时） |
| create_time | DATETIME | 创建时间 |

### 11. 管理员表 (admins)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| username | VARCHAR(50) | 用户名 |
| password | VARCHAR(255) | 密码（加密） |
| email | VARCHAR(100) | 邮箱 |
| role_id | INT | 角色ID |
| status | ENUM | 状态（active/disabled） |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

### 12. 角色表 (roles)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| name | VARCHAR(50) | 角色名称 |
| code | VARCHAR(50) | 角色代码 |
| description | VARCHAR(255) | 描述 |
| status | ENUM | 状态（active/disabled） |
| create_time | DATETIME | 创建时间 |

### 13. 菜单表 (menus)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| parent_id | INT | 父级ID |
| name | VARCHAR(50) | 菜单名称 |
| path | VARCHAR(100) | 路由路径 |
| component | VARCHAR(100) | 组件路径 |
| icon | VARCHAR(50) | 图标 |
| sort | INT | 排序 |
| status | ENUM | 状态（active/disabled） |
| create_time | DATETIME | 创建时间 |

### 14. 角色权限表 (role_permissions)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| role_id | INT | 角色ID |
| menu_id | INT | 菜单ID |
| create_time | DATETIME | 创建时间 |

### 15. 操作日志表 (logs)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| user_id | INT | 用户ID |
| user_name | VARCHAR(50) | 用户名 |
| action | VARCHAR(50) | 操作类型 |
| module | VARCHAR(50) | 模块 |
| description | VARCHAR(255) | 操作描述 |
| ip | VARCHAR(50) | IP地址 |
| user_agent | VARCHAR(255) | User-Agent |
| create_time | DATETIME | 操作时间 |

### 16. 通知公告表 (announcements)

| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | INT | 主键，自增 |
| title | VARCHAR(200) | 标题 |
| type | ENUM | 类型（system/activity/update/maintenance） |
| content | TEXT | 内容 |
| status | ENUM | 状态（draft/published） |
| views | INT | 浏览量 |
| publish_time | DATETIME | 发布时间 |
| create_time | DATETIME | 创建时间 |
| update_time | DATETIME | 更新时间 |

## 索引设计

- `users`: phone (唯一索引), email (唯一索引)
- `attractions`: name (普通索引), status (普通索引)
- `orders`: order_no (唯一索引), user_id (普通索引), status (普通索引), create_time (普通索引)
- `coupons`: status (普通索引)
- `logs`: user_id (普通索引), create_time (普通索引)

## 关系图

```
users 1 ──── n orders
users 1 ──── n favorites
users 1 ──── n user_coupons
users 1 ──── n trips
trips 1 ──── n trip_items
attractions 1 ──── n orders
attractions 1 ──── n favorites
hotels 1 ──── n orders
hotels 1 ──── n favorites
restaurants 1 ──── n orders
restaurants 1 ──── n favorites
coupons 1 ──── n user_coupons
roles 1 ──── n admins
roles 1 ──── n role_permissions
menus 1 ──── n role_permissions
```
