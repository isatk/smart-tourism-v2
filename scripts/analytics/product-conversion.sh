#!/bin/bash
# =====================================================
# 产品转化率分析
# 分析浏览-下单-支付的转化漏斗
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "产品转化率分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 景点转化漏斗
echo ""
echo "【景点产品转化漏斗】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    '浏览量(收藏)' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM favorites WHERE type = 'attraction'
UNION ALL
SELECT 
    '下单量' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM orders WHERE type = 'attraction'
UNION ALL
SELECT 
    '支付量' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM orders WHERE type = 'attraction' AND status IN ('paid', 'used');
" 2>/dev/null

# 酒店转化漏斗
echo ""
echo "【酒店产品转化漏斗】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    '浏览量(收藏)' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM favorites WHERE type = 'hotel'
UNION ALL
SELECT 
    '下单量' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM orders WHERE type = 'hotel'
UNION ALL
SELECT 
    '支付量' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM orders WHERE type = 'hotel' AND status IN ('paid', 'used');
" 2>/dev/null

# 餐厅转化漏斗
echo ""
echo "【餐厅产品转化漏斗】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    '浏览量(收藏)' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM favorites WHERE type = 'restaurant'
UNION ALL
SELECT 
    '下单量' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM orders WHERE type = 'restaurant'
UNION ALL
SELECT 
    '支付量' AS 阶段,
    COUNT(DISTINCT user_id) AS 用户数,
    COUNT(*) AS 操作次数
FROM orders WHERE type = 'restaurant' AND status IN ('paid', 'used');
" 2>/dev/null

# 转化率计算
echo ""
echo "【各产品类型转化率汇总】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    CONCAT(ROUND(COUNT(CASE WHEN status IN ('paid', 'used') THEN 1 END) * 100.0 / COUNT(*), 2), '%') AS 下单支付率
FROM orders
WHERE type IN ('attraction', 'hotel', 'restaurant')
GROUP BY type;
" 2>/dev/null

# 各产品详情转化
echo ""
echo "【景点详情转化率 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    a.id AS 景点ID,
    a.name AS 景点名称,
    a.price AS 票价,
    IFNULL(f.fav_count, 0) AS 收藏数,
    IFNULL(o.order_count, 0) AS 下单数,
    IFNULL(o.paid_count, 0) AS 支付数,
    ROUND(IFNULL(o.paid_count, 0) * 100.0 / NULLIF(f.fav_count, 0), 2) AS 收藏支付率
FROM attractions a
LEFT JOIN (
    SELECT item_id, COUNT(*) as fav_count 
    FROM favorites WHERE type = 'attraction' 
    GROUP BY item_id
) f ON a.id = f.item_id
LEFT JOIN (
    SELECT 
        item_id,
        COUNT(*) as order_count,
        SUM(CASE WHEN status IN ('paid', 'used') THEN 1 ELSE 0 END) as paid_count
    FROM orders WHERE type = 'attraction'
    GROUP BY item_id
) o ON a.id = o.item_id
WHERE a.status = 1
ORDER BY 收藏数 DESC
LIMIT 10;
" 2>/dev/null

echo ""
echo "=============================================="
