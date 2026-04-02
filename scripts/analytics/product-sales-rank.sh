#!/bin/bash
# =====================================================
# 产品销量排行分析
# 分析各产品类别的销量情况
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "产品销量排行分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 景点门票销量排行
echo ""
echo "【景点门票销量 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    o.item_id AS 景点ID,
    o.item_name AS 景点名称,
    COUNT(*) AS 订单数,
    SUM(o.quantity) AS 售出票数,
    SUM(o.actual_price) AS 实收金额
FROM orders o
WHERE o.type = 'attraction' AND o.status IN ('paid', 'used')
GROUP BY o.item_id, o.item_name
ORDER BY 售出票数 DESC
LIMIT 10;
" 2>/dev/null

# 酒店房间销量排行
echo ""
echo "【酒店房间销量 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    o.item_id AS 酒店ID,
    o.item_name AS 酒店名称,
    COUNT(*) AS 订单数,
    SUM(o.quantity) AS 订房间夜,
    SUM(o.actual_price) AS 实收金额
FROM orders o
WHERE o.type = 'hotel' AND o.status IN ('paid', 'used')
GROUP BY o.item_id, o.item_name
ORDER BY 订房间夜 DESC
LIMIT 10;
" 2>/dev/null

# 餐厅套餐销量排行
echo ""
echo "【餐厅套餐销量 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    o.item_id AS 餐厅ID,
    o.item_name AS 餐厅名称,
    COUNT(*) AS 订单数,
    SUM(o.quantity) AS 售出份数,
    SUM(o.actual_price) AS 实收金额
FROM orders o
WHERE o.type = 'restaurant' AND o.status IN ('paid', 'used')
GROUP BY o.item_id, o.item_name
ORDER BY 售出份数 DESC
LIMIT 10;
" 2>/dev/null

# 各类别销售占比
echo ""
echo "【各产品类别销售占比】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COUNT(*) AS 订单数,
    SUM(quantity) AS 售出总量,
    SUM(actual_price) AS 实收金额,
    ROUND(SUM(actual_price) * 100.0 / (SELECT SUM(actual_price) FROM orders WHERE status IN ('paid', 'used')), 2) AS 占比
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY type;
" 2>/dev/null

# 输出到CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type,
    item_id,
    item_name,
    COUNT(*) as order_count,
    SUM(quantity) as total_qty,
    SUM(actual_price) as total_amount
FROM orders
WHERE status IN ('paid', 'used')
GROUP BY type, item_id, item_name
ORDER BY type, total_qty DESC;
" 2>/dev/null > "$OUTPUT_DIR/product-sales-rank.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/product-sales-rank.csv"
echo "=============================================="
