#!/bin/bash
# =====================================================
# 用户拉新成本分析
# 分析各渠道用户获取成本
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "用户拉新成本分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体用户统计
echo ""
echo "【用户整体统计】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COUNT(*) AS 总用户数,
    SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END) AS 活跃用户,
    COUNT(DISTINCT DATE(create_time)) AS 注册天数,
    ROUND(COUNT(*) / COUNT(DISTINCT DATE(create_time)), 2) AS 日均注册
FROM users;
" 2>/dev/null

# 用户增长趋势
echo ""
echo "【用户增长趋势】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(create_time, '%Y-%m') AS 月份,
    COUNT(*) AS 新增用户,
    SUM(CASE WHEN last_login_time IS NOT NULL AND TIMESTAMPDIFF(DAY, last_login_time, NOW()) <= 7 THEN 1 ELSE 0 END) AS 活跃用户(7天内)
FROM users
GROUP BY DATE_FORMAT(create_time, '%Y-%m')
ORDER BY 月份;
" 2>/dev/null

# 用户活跃度分析
echo ""
echo "【用户活跃度分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN last_login_time IS NULL THEN '从未登录'
        WHEN TIMESTAMPDIFF(DAY, last_login_time, NOW()) <= 7 THEN '高度活跃(7天内)'
        WHEN TIMESTAMPDIFF(DAY, last_login_time, NOW()) <= 30 THEN '活跃(30天内)'
        WHEN TIMESTAMPDIFF(DAY, last_login_time, NOW()) <= 90 THEN '沉默(90天内)'
        ELSE '流失(90天外)'
    END AS 活跃状态,
    COUNT(*) AS 用户数,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM users), 2) AS 占比
FROM users
GROUP BY 活跃状态
ORDER BY 占比 DESC;
" 2>/dev/null

# 用户价值分层
echo ""
echo "【用户价值分层】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN total_amount IS NULL THEN '无消费'
        WHEN total_amount < 100 THEN '低价值(<100元)'
        WHEN total_amount < 500 THEN '中价值(100-500元)'
        WHEN total_amount < 1000 THEN '高价值(500-1000元)'
        ELSE 'VIP用户(1000元+)'
    END AS 用户分层,
    COUNT(*) AS 用户数,
    SUM(total_orders) AS 总订单数,
    SUM(total_amount) AS 总消费额,
    ROUND(AVG(total_amount), 2) AS 平均消费
FROM (
    SELECT 
        u.id,
        u.create_time,
        IFNULL(SUM(o.actual_price), 0) AS total_amount,
        COUNT(o.id) AS total_orders
    FROM users u
    LEFT JOIN orders o ON u.id = o.user_id AND o.status IN ('paid', 'used')
    GROUP BY u.id, u.create_time
) t
GROUP BY 用户分层
ORDER BY MIN(total_amount);
" 2>/dev/null

# 用户获客成本估算
echo ""
echo "【用户获客成本估算】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(create_time, '%Y-%m') AS 月份,
    COUNT(*) AS 新增用户,
    SUM(coupon_amount) AS 优惠券成本,
    SUM(coupon_amount) / COUNT(*) AS 人均优惠成本
FROM (
    SELECT 
        u.id,
        u.create_time,
        IFNULL(SUM(o.coupon_amount), 0) AS coupon_amount
    FROM users u
    LEFT JOIN orders o ON u.id = o.user_id AND o.coupon_id IS NOT NULL
    GROUP BY u.id, u.create_time
) t
GROUP BY DATE_FORMAT(create_time, '%Y-%m')
ORDER BY 月份;
" 2>/dev/null

# 高价值用户特征
echo ""
echo "【高价值用户特征】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    u.city AS 城市,
    COUNT(*) AS 高价值用户数,
    ROUND(AVG(o.total_orders), 2) AS 平均订单数,
    ROUND(AVG(o.total_amount), 2) AS 平均消费额
FROM users u
JOIN (
    SELECT 
        user_id,
        COUNT(*) AS total_orders,
        SUM(actual_price) AS total_amount
    FROM orders
    WHERE status IN ('paid', 'used')
    GROUP BY user_id
    HAVING SUM(actual_price) >= 500
) o ON u.id = o.user_id
GROUP BY u.city
ORDER BY 高价值用户数 DESC
LIMIT 10;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(u.create_time, '%Y-%m') as month,
    u.city,
    u.source,
    COUNT(*) as new_users,
    SUM(o.order_count) as total_orders,
    SUM(o.total_amount) as total_amount
FROM users u
LEFT JOIN (
    SELECT 
        user_id,
        COUNT(*) as order_count,
        SUM(actual_price) as total_amount
    FROM orders
    WHERE status IN ('paid', 'used')
    GROUP BY user_id
) o ON u.id = o.user_id
GROUP BY DATE_FORMAT(u.create_time, '%Y-%m'), u.city, u.source
ORDER BY month;
" 2>/dev/null > "$OUTPUT_DIR/user-acquisition-cost.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/user-acquisition-cost.csv"
echo "=============================================="
