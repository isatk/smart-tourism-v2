#!/bin/bash
# =====================================================
# ROI分析
# 分析营销投入产出比
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "ROI分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体营收统计
echo ""
echo "【整体营收统计】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COUNT(*) AS 总订单数,
    SUM(total_price) AS 原价总额,
    SUM(discount_price) AS 折扣总额,
    SUM(actual_price) AS 实收总额,
    SUM(coupon_amount) AS 优惠券成本,
    ROUND(AVG(actual_price), 2) AS 平均客单价
FROM orders
WHERE status IN ('paid', 'used');
" 2>/dev/null

# 各产品类型营收
echo ""
echo "【各产品类型营收】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COUNT(*) AS 订单数,
    SUM(total_price) AS 原价总额,
    SUM(actual_price) AS 实收总额,
    SUM(coupon_amount) AS 优惠成本,
    ROUND(SUM(actual_price) * 100.0 / (SELECT SUM(actual_price) FROM orders WHERE status IN ('paid', 'used')), 2) AS 营收占比
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY type;
" 2>/dev/null

# 月度ROI趋势
echo ""
echo "【月度营收趋势】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(create_time, '%Y-%m') AS 月份,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    SUM(coupon_amount) AS 优惠成本,
    ROUND(SUM(actual_price) / NULLIF(SUM(coupon_amount), 0), 2) AS ROI,
    ROUND(AVG(actual_price), 2) AS 平均客单价
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY DATE_FORMAT(create_time, '%Y-%m')
ORDER BY 月份;
" 2>/dev/null

# 营销成本占比
echo ""
echo "【营销成本占比】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    SUM(coupon_amount) AS 优惠券总成本,
    SUM(discount_price) AS 折扣总成本,
    SUM(coupon_amount) + SUM(discount_price) AS 总营销成本,
    SUM(actual_price) AS 总营收,
    ROUND((SUM(coupon_amount) + SUM(discount_price)) * 100.0 / SUM(actual_price), 2) AS 营销成本率
FROM orders
WHERE status IN ('paid', 'used');
" 2>/dev/null

# 用户生命周期价值
echo ""
echo "【用户生命周期价值(LTV)】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COUNT(DISTINCT user_id) AS 付费用户数,
    SUM(actual_price) AS 总营收,
    ROUND(SUM(actual_price) / COUNT(DISTINCT user_id), 2) AS ARPU,
    ROUND(SUM(actual_price) / COUNT(DISTINCT user_id) / 30, 2) AS 日均贡献
FROM orders
WHERE status IN ('paid', 'used');
" 2>/dev/null

# 各渠道ROI
echo ""
echo "【用户来源ROI】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COALESCE(u.source, '未知') AS 用户来源,
    COUNT(DISTINCT u.id) AS 用户数,
    COUNT(DISTINCT o.user_id) AS 付费用户数,
    COUNT(*) AS 订单数,
    SUM(o.actual_price) AS 总营收,
    ROUND(SUM(o.actual_price) / COUNT(DISTINCT u.id), 2) AS 人均贡献
FROM users u
LEFT JOIN orders o ON u.id = o.user_id AND o.status IN ('paid', 'used')
GROUP BY u.source
ORDER BY 人均贡献 DESC;
" 2>/dev/null

# 退款对ROI影响
echo ""
echo "【退款对ROI影响】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    '已完成订单' AS 订单类型,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 营收,
    0 AS 退款金额
FROM orders WHERE status IN ('paid', 'used')
UNION ALL
SELECT 
    '退款订单' AS 订单类型,
    COUNT(*) AS 订单数,
    0 AS 营收,
    SUM(actual_price) AS 退款金额
FROM orders WHERE status IN ('refund');
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(create_time, '%Y-%m') as month,
    type,
    COUNT(*) as orders,
    SUM(total_price) as gross,
    SUM(actual_price) as net,
    SUM(coupon_amount) as coupon_cost,
    SUM(discount_price) as discount_cost
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY DATE_FORMAT(create_time, '%Y-%m'), type
ORDER BY month;
" 2>/dev/null > "$OUTPUT_DIR/roi-analysis.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/roi-analysis.csv"
echo "=============================================="
