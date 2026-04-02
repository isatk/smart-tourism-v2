#!/bin/bash
# =====================================================
# 支付方式偏好分析
# 分析用户支付方式选择
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "支付方式偏好分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体支付方式分布
echo ""
echo "【支付方式分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    '微信支付' AS 支付方式,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 支付金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders WHERE status IN ('paid', 'used')), 2) AS 订单占比
FROM orders
WHERE status IN ('paid', 'used');
" 2>/dev/null

# 各产品类型支付方式
echo ""
echo "【各产品类型支付方式】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 支付金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY type;
" 2>/dev/null

# 支付时间段分析
echo ""
echo "【支付时间分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN HOUR(pay_time) BETWEEN 0 AND 6 THEN '凌晨(0-6点)'
        WHEN HOUR(pay_time) BETWEEN 7 AND 12 THEN '上午(7-12点)'
        WHEN HOUR(pay_time) BETWEEN 13 AND 18 THEN '下午(13-18点)'
        ELSE '晚上(19-24点)'
    END AS 时段,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 支付金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价
FROM orders
WHERE status IN ('paid', 'used') AND pay_time IS NOT NULL
GROUP BY 时段
ORDER BY 订单数 DESC;
" 2>/dev/null

# 支付金额分布
echo ""
echo "【支付金额区间分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN actual_price < 50 THEN '0-50元'
        WHEN actual_price < 100 THEN '50-100元'
        WHEN actual_price < 200 THEN '100-200元'
        WHEN actual_price < 500 THEN '200-500元'
        WHEN actual_price < 1000 THEN '500-1000元'
        ELSE '1000元以上'
    END AS 金额区间,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 支付金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders WHERE status IN ('paid', 'used')), 2) AS 订单占比
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY 金额区间
ORDER BY MIN(actual_price);
" 2>/dev/null

# 各产品类型客单价对比
echo ""
echo "【各产品类型客单价对比】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COUNT(*) AS 订单数,
    MIN(actual_price) AS 最低价,
    MAX(actual_price) AS 最高价,
    ROUND(AVG(actual_price), 2) AS 平均客单价,
    ROUND(SUM(actual_price), 2) AS 总收入
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY type;
" 2>/dev/null

# 优惠券使用与支付
echo ""
echo "【优惠券使用分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE WHEN coupon_id IS NOT NULL AND coupon_id > 0 THEN '使用优惠券' ELSE '未使用优惠券' END AS 优惠券使用,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价,
    ROUND(SUM(coupon_amount), 2) AS 优惠券优惠总额
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY CASE WHEN coupon_id IS NOT NULL AND coupon_id > 0 THEN '使用优惠券' ELSE '未使用优惠券' END;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type,
    CASE WHEN coupon_id IS NOT NULL AND coupon_id > 0 THEN 'used' ELSE 'unused' END as coupon_status,
    CASE 
        WHEN actual_price < 50 THEN '0-50'
        WHEN actual_price < 100 THEN '50-100'
        WHEN actual_price < 200 THEN '100-200'
        WHEN actual_price < 500 THEN '200-500'
        WHEN actual_price < 1000 THEN '500-1000'
        ELSE '1000+'
    END as price_range,
    COUNT(*) as order_count,
    SUM(actual_price) as total_amount,
    SUM(coupon_amount) as coupon_discount
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY type, coupon_status, price_range;
" 2>/dev/null > "$OUTPUT_DIR/payment-method.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/payment-method.csv"
echo "=============================================="
