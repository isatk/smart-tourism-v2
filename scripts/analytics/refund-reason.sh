#!/bin/bash
# =====================================================
# 退款原因分析
# 分析用户退款/取消订单的原因
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "退款原因分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体退款取消统计
echo ""
echo "【退款/取消订单统计】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    status AS 订单状态,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 涉及金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS 占比
FROM orders
WHERE status IN ('refund', 'cancelled')
GROUP BY status;
" 2>/dev/null

# 退款原因分布
echo ""
echo "【退款原因分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COALESCE(cancel_reason, '未填写原因') AS 退款原因,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 退款金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders WHERE status IN ('refund', 'cancelled')), 2) AS 占比
FROM orders
WHERE status IN ('refund', 'cancelled')
GROUP BY cancel_reason
ORDER BY 订单数 DESC;
" 2>/dev/null

# 各产品类型退款原因
echo ""
echo "【各产品类型退款原因】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COALESCE(cancel_reason, '未填写原因') AS 退款原因,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 退款金额
FROM orders
WHERE status IN ('refund', 'cancelled')
GROUP BY type, cancel_reason
ORDER BY type, 订单数 DESC;
" 2>/dev/null

# 退款时间分析
echo ""
echo "【退款时间分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(cancel_time, '%Y-%m') AS 月份,
    COUNT(*) AS 退款订单数,
    SUM(actual_price) AS 退款金额
FROM orders
WHERE status IN ('refund', 'cancelled') AND cancel_time IS NOT NULL
GROUP BY DATE_FORMAT(cancel_time, '%Y-%m')
ORDER BY 月份 DESC;
" 2>/dev/null

# 下单到退款的时间间隔
echo ""
echo "【下单到退款时间间隔】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN TIMESTAMPDIFF(HOUR, create_time, cancel_time) < 1 THEN '1小时内'
        WHEN TIMESTAMPDIFF(HOUR, create_time, cancel_time) < 6 THEN '1-6小时'
        WHEN TIMESTAMPDIFF(HOUR, create_time, cancel_time) < 24 THEN '6-24小时'
        WHEN TIMESTAMPDIFF(DAY, create_time, cancel_time) < 3 THEN '1-3天'
        ELSE '3天以上'
    END AS 退款时段,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 退款金额
FROM orders
WHERE status IN ('refund', 'cancelled') AND cancel_time IS NOT NULL
GROUP BY 退款时段
ORDER BY MIN(TIMESTAMPDIFF(HOUR, create_time, cancel_time));
" 2>/dev/null

# 高频退款用户
echo ""
echo "【高频退款用户 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    o.user_id AS 用户ID,
    u.nickname AS 用户昵称,
    u.phone AS 手机号,
    COUNT(*) AS 退款订单数,
    SUM(o.actual_price) AS 退款金额
FROM orders o
LEFT JOIN users u ON o.user_id = u.id
WHERE o.status IN ('refund', 'cancelled')
GROUP BY o.user_id, u.nickname, u.phone
HAVING 退款订单数 >= 2
ORDER BY 退款订单数 DESC, 退款金额 DESC
LIMIT 10;
" 2>/dev/null

# 退款产品排行
echo ""
echo "【高退款产品排行 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    item_id AS 产品ID,
    item_name AS 产品名称,
    type AS 产品类型,
    COUNT(*) AS 退款订单数,
    SUM(actual_price) AS 退款金额,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders WHERE item_id = o.item_id AND type = o.type), 2) AS 退款率
FROM orders o
WHERE status IN ('refund', 'cancelled')
GROUP BY item_id, item_name, type
ORDER BY 退款订单数 DESC
LIMIT 10;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type,
    item_id,
    item_name,
    cancel_reason,
    COUNT(*) as refund_count,
    SUM(actual_price) as refund_amount,
    MIN(create_time) as first_refund_time,
    MAX(cancel_time) as last_refund_time
FROM orders
WHERE status IN ('refund', 'cancelled')
GROUP BY type, item_id, item_name, cancel_reason;
" 2>/dev/null > "$OUTPUT_DIR/refund-reason.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/refund-reason.csv"
echo "=============================================="
