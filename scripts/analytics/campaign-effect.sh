#!/bin/bash
# =====================================================
# 活动转化效果分析
# 分析各类营销活动的效果
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "活动转化效果分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 优惠券活动效果
echo ""
echo "【优惠券活动效果】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    c.name AS 活动名称,
    c.type AS 适用范围,
    c.amount AS 优惠力度,
    COUNT(DISTINCT o.user_id) AS 参与用户数,
    COUNT(*) AS 转化订单数,
    SUM(o.total_price) AS 原价总额,
    SUM(o.actual_price) AS 实收总额,
    SUM(o.coupon_amount) AS 优惠总额,
    ROUND(AVG(o.actual_price), 2) AS 平均客单价
FROM orders o
JOIN coupons c ON o.coupon_id = c.id
WHERE o.status IN ('paid', 'used') AND o.coupon_id IS NOT NULL
GROUP BY c.id, c.name, c.type, c.amount
ORDER BY 转化订单数 DESC;
" 2>/dev/null

# 无优惠券vs有优惠券对比
echo ""
echo "【优惠券活动效果对比】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    '使用优惠券' AS 活动类型,
    COUNT(DISTINCT user_id) AS 参与用户数,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价
FROM orders
WHERE status IN ('paid', 'used') AND coupon_id IS NOT NULL
UNION ALL
SELECT 
    '未使用优惠券' AS 活动类型,
    COUNT(DISTINCT user_id) AS 参与用户数,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价
FROM orders
WHERE status IN ('paid', 'used') AND (coupon_id IS NULL OR coupon_id = 0);
" 2>/dev/null

# 用户参与活动分析
echo ""
echo "【活动参与用户分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN u.create_time >= DATE_SUB(NOW(), INTERVAL 7 DAY) THEN '新用户(7天内)'
        WHEN u.create_time >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN '次新用户(30天内)'
        ELSE '老用户'
    END AS 用户类型,
    COUNT(DISTINCT o.user_id) AS 参与用户数,
    COUNT(*) AS 参与订单数,
    SUM(o.coupon_amount) AS 获得优惠
FROM orders o
JOIN users u ON o.user_id = u.id
WHERE o.status IN ('paid', 'used') AND o.coupon_id IS NOT NULL
GROUP BY 用户类型;
" 2>/dev/null

# 活动时间段效果
echo ""
echo "【活动时间分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(o.create_time, '%Y-%m') AS 月份,
    c.name AS 活动名称,
    COUNT(*) AS 订单数,
    SUM(o.coupon_amount) AS 优惠金额,
    ROUND(AVG(o.coupon_amount), 2) AS 平均优惠
FROM orders o
JOIN coupons c ON o.coupon_id = c.id
WHERE o.status IN ('paid', 'used') AND o.coupon_id IS NOT NULL
GROUP BY DATE_FORMAT(o.create_time, '%Y-%m'), c.id, c.name
ORDER BY 月份 DESC, 订单数 DESC;
" 2>/dev/null

# ROI计算（简化版）
echo ""
echo "【活动ROI分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    c.name AS 活动名称,
    c.amount AS 券面值,
    COUNT(*) AS 使用次数,
    SUM(o.coupon_amount) AS 优惠成本,
    SUM(o.actual_price) AS 实收金额,
    ROUND(SUM(o.actual_price) / NULLIF(SUM(o.coupon_amount), 0), 2) AS ROI
FROM orders o
JOIN coupons c ON o.coupon_id = c.id
WHERE o.status IN ('paid', 'used') AND o.coupon_id IS NOT NULL
GROUP BY c.id, c.name, c.amount;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    c.id as coupon_id,
    c.name as campaign_name,
    c.type,
    c.amount as coupon_value,
    COUNT(DISTINCT o.user_id) as users,
    COUNT(*) as orders,
    SUM(o.total_price) as gross_amount,
    SUM(o.actual_price) as net_amount,
    SUM(o.coupon_amount) as discount
FROM orders o
JOIN coupons c ON o.coupon_id = c.id
WHERE o.status IN ('paid', 'used') AND o.coupon_id IS NOT NULL
GROUP BY c.id, c.name, c.type, c.amount;
" 2>/dev/null > "$OUTPUT_DIR/campaign-effect.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/campaign-effect.csv"
echo "=============================================="
