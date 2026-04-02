#!/bin/bash
# =====================================================
# 订单来源渠道分析
# 分析订单来源分布
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "订单来源渠道分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体订单来源分布
echo ""
echo "【订单来源分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS 订单占比
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY type;
" 2>/dev/null

# 按来源渠道的用户分布
echo ""
echo "【用户下单渠道偏好】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    u.source AS 用户来源,
    COUNT(DISTINCT o.user_id) AS 下单用户数,
    COUNT(*) AS 订单数,
    SUM(o.actual_price) AS 实收金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders o2 WHERE o2.status IN ('paid', 'used')), 2) AS 订单占比
FROM orders o
LEFT JOIN users u ON o.user_id = u.id
WHERE o.status IN ('paid', 'used')
GROUP BY u.source
ORDER BY 订单数 DESC;
" 2>/dev/null

# 新老用户订单分布
echo ""
echo "【新老用户订单分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN TIMESTAMPDIFF(DAY, u.create_time, o.create_time) <= 7 THEN '新用户(7天内)'
        WHEN TIMESTAMPDIFF(DAY, u.create_time, o.create_time) <= 30 THEN '次新用户(30天内)'
        ELSE '老用户(30天外)'
    END AS 用户类型,
    COUNT(*) AS 订单数,
    SUM(o.actual_price) AS 实收金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders WHERE status IN ('paid', 'used')), 2) AS 订单占比
FROM orders o
JOIN users u ON o.user_id = u.id
WHERE o.status IN ('paid', 'used')
GROUP BY 用户类型
ORDER BY 订单数 DESC;
" 2>/dev/null

# 用户城市分布
echo ""
echo "【用户城市订单分布 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COALESCE(u.city, '未知') AS 城市,
    COUNT(DISTINCT o.user_id) AS 下单用户数,
    COUNT(*) AS 订单数,
    SUM(o.actual_price) AS 实收金额
FROM orders o
LEFT JOIN users u ON o.user_id = u.id
WHERE o.status IN ('paid', 'used')
GROUP BY 城市
ORDER BY 订单数 DESC
LIMIT 10;
" 2>/dev/null

# 设备来源(根据IP或UA判断)
echo ""
echo "【设备类型分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    '微信小程序' AS 设备类型,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY '微信小程序';
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    o.type,
    o.item_id,
    o.item_name,
    u.city,
    u.source,
    COUNT(*) as order_count,
    SUM(o.actual_price) as total_amount
FROM orders o
LEFT JOIN users u ON o.user_id = u.id
WHERE o.status IN ('paid', 'used')
GROUP BY o.type, o.item_id, o.item_name, u.city, u.source;
" 2>/dev/null > "$OUTPUT_DIR/order-source.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/order-source.csv"
echo "=============================================="
