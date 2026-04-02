#!/bin/bash
# =====================================================
# 优惠券使用率分析
# 分析优惠券的领取和使用情况
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "优惠券使用率分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体优惠券统计
echo ""
echo "【优惠券整体统计】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    (SELECT COUNT(*) FROM coupons WHERE status = 1) AS 发行优惠券数,
    (SELECT COUNT(*) FROM user_coupons) AS 领取总数,
    (SELECT COUNT(*) FROM user_coupons WHERE status = 'used') AS 已使用数,
    (SELECT COUNT(*) FROM user_coupons WHERE status = 'expired') AS 已过期数,
    (SELECT COUNT(*) FROM user_coupons WHERE status = 'unused') AS 未使用数;
" 2>/dev/null

# 优惠券领取使用率
echo ""
echo "【各优惠券领取使用率】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    c.id AS 券ID,
    c.name AS 券名称,
    c.type AS 适用范围,
    c.amount AS 优惠金额,
    c.total_count AS 发行数量,
    c.remain_count AS 剩余数量,
    (SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id) AS 领取数量,
    (SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id AND status = 'used') AS 已使用,
    (SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id AND status = 'expired') AS 已过期,
    ROUND((SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id AND status = 'used') * 100.0 / NULLIF((SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id), 0), 2) AS 使用率
FROM coupons c
WHERE c.status = 1
ORDER BY 使用率 DESC;
" 2>/dev/null

# 各产品类型优惠券使用
echo ""
echo "【各产品类型优惠券使用】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    o.type AS 产品类型,
    COUNT(*) AS 使用优惠券订单数,
    SUM(coupon_amount) AS 优惠券优惠总额,
    ROUND(AVG(coupon_amount), 2) AS 平均优惠金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders WHERE status IN ('paid', 'used') AND coupon_id IS NOT NULL), 2) AS 占比
FROM orders o
WHERE o.status IN ('paid', 'used') AND o.coupon_id IS NOT NULL
GROUP BY o.type;
" 2>/dev/null

# 优惠券使用时间段
echo ""
echo "【优惠券领取时间分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(receive_time, '%Y-%m') AS 月份,
    COUNT(*) AS 领取数量,
    SUM(CASE WHEN status = 'used' THEN 1 ELSE 0 END) AS 已使用,
    SUM(CASE WHEN status = 'expired' THEN 1 ELSE 0 END) AS 已过期,
    ROUND(SUM(CASE WHEN status = 'used' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS 使用率
FROM user_coupons
GROUP BY DATE_FORMAT(receive_time, '%Y-%m')
ORDER BY 月份 DESC;
" 2>/dev/null

# 优惠券核销率
echo ""
echo "【优惠券核销率分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN expire_time < NOW() THEN '已过期'
        WHEN status = 'used' THEN '已使用'
        ELSE '未使用'
    END AS 状态,
    COUNT(*) AS 数量,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM user_coupons), 2) AS 占比
FROM user_coupons
GROUP BY 状态;
" 2>/dev/null

# 优惠金额贡献
echo ""
echo "【优惠券优惠金额贡献】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    c.type AS 适用范围,
    c.name AS 券名称,
    COUNT(DISTINCT o.user_id) AS 使用用户数,
    COUNT(*) AS 使用订单数,
    SUM(o.coupon_amount) AS 优惠总额
FROM orders o
JOIN coupons c ON o.coupon_id = c.id
WHERE o.status IN ('paid', 'used') AND o.coupon_id IS NOT NULL
GROUP BY c.type, c.name
ORDER BY 优惠总额 DESC;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    c.id,
    c.name,
    c.type,
    c.amount,
    c.total_count,
    c.remain_count,
    (SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id) as received,
    (SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id AND status = 'used') as used,
    (SELECT COUNT(*) FROM user_coupons WHERE coupon_id = c.id AND status = 'expired') as expired
FROM coupons c
WHERE c.status = 1;
" 2>/dev/null > "$OUTPUT_DIR/coupon-usage.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/coupon-usage.csv"
echo "=============================================="
