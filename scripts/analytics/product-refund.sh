#!/bin/bash
# =====================================================
# 产品退订率分析
# 分析各产品类型的退款情况
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "产品退订率分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体退款率统计
echo ""
echo "【整体退款率统计】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COUNT(*) AS 总订单数,
    SUM(CASE WHEN status = 'refund' THEN 1 ELSE 0 END) AS 退款订单数,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS 取消订单数,
    ROUND(SUM(CASE WHEN status = 'refund' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS 退款率,
    ROUND(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS 取消率,
    SUM(CASE WHEN status = 'refund' THEN actual_price ELSE 0 END) AS 退款金额
FROM orders;
" 2>/dev/null

# 按产品类型退款率
echo ""
echo "【各产品类型退款率】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COUNT(*) AS 总订单数,
    SUM(CASE WHEN status = 'refund' THEN 1 ELSE 0 END) AS 退款订单数,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS 取消订单数,
    ROUND(SUM(CASE WHEN status = 'refund' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS 退款率,
    SUM(CASE WHEN status = 'refund' THEN actual_price ELSE 0 END) AS 退款金额,
    SUM(CASE WHEN status = 'refund' THEN actual_price ELSE 0 END) / SUM(actual_price) * 100 AS 退款金额占比
FROM orders
GROUP BY type;
" 2>/dev/null

# 退款原因分析
echo ""
echo "【退款原因分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    cancel_reason AS 退款原因,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 退款金额
FROM orders
WHERE status IN ('refund', 'cancelled') AND cancel_reason IS NOT NULL AND cancel_reason != ''
GROUP BY cancel_reason
ORDER BY 订单数 DESC;
" 2>/dev/null

# 高退款产品排行
echo ""
echo "【高退款产品排行 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    item_id AS 产品ID,
    item_name AS 产品名称,
    type AS 产品类型,
    COUNT(*) AS 总订单数,
    SUM(CASE WHEN status = 'refund' THEN 1 ELSE 0 END) AS 退款订单数,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS 取消订单数,
    ROUND(SUM(CASE WHEN status IN ('refund', 'cancelled') THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS 总退款取消率
FROM orders
WHERE status IN ('refund', 'cancelled')
GROUP BY item_id, item_name, type
HAVING 总订单数 >= 5
ORDER BY 总退款取消率 DESC
LIMIT 10;
" 2>/dev/null

# 退款时间分布
echo ""
echo "【退款时间分布(按取消时间)】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(cancel_time, '%Y-%m') AS 月份,
    type AS 产品类型,
    COUNT(*) AS 退款订单数,
    SUM(actual_price) AS 退款金额
FROM orders
WHERE status IN ('refund', 'cancelled') AND cancel_time IS NOT NULL
GROUP BY DATE_FORMAT(cancel_time, '%Y-%m'), type
ORDER BY 月份 DESC, 退款订单数 DESC;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type,
    item_id,
    item_name,
    COUNT(*) as total_orders,
    SUM(CASE WHEN status = 'refund' THEN 1 ELSE 0 END) as refund_orders,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancel_orders,
    SUM(CASE WHEN status IN ('refund', 'cancelled') THEN actual_price ELSE 0 END) as refund_amount
FROM orders
GROUP BY type, item_id, item_name;
" 2>/dev/null > "$OUTPUT_DIR/product-refund.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/product-refund.csv"
echo "=============================================="
