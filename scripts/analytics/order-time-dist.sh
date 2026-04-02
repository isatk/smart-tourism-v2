#!/bin/bash
# =====================================================
# 订单时段分布分析
# 分析订单的时间分布规律
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "订单时段分布分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 按小时分布
echo ""
echo "【订单小时分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    HOUR(create_time) AS 小时,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额
FROM orders
WHERE status IN ('paid', 'used') AND create_time IS NOT NULL
GROUP BY HOUR(create_time)
ORDER BY 小时;
" 2>/dev/null

# 按星期分布
echo ""
echo "【订单星期分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE DAYOFWEEK(create_time)
        WHEN 1 THEN '周日'
        WHEN 2 THEN '周一'
        WHEN 3 THEN '周二'
        WHEN 4 THEN '周三'
        WHEN 5 THEN '周四'
        WHEN 6 THEN '周五'
        WHEN 7 THEN '周六'
    END AS 星期,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价
FROM orders
WHERE status IN ('paid', 'used') AND create_time IS NOT NULL
GROUP BY DAYOFWEEK(create_time)
ORDER BY DAYOFWEEK(create_time);
" 2>/dev/null

# 按月份分布
echo ""
echo "【订单月份分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(create_time, '%Y-%m') AS 月份,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价,
    SUM(CASE WHEN status = 'used' THEN 1 ELSE 0 END) AS 已使用订单
FROM orders
WHERE create_time IS NOT NULL
GROUP BY DATE_FORMAT(create_time, '%Y-%m')
ORDER BY 月份;
" 2>/dev/null

# 周末vs工作日对比
echo ""
echo "【周末vs工作日对比】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    CASE 
        WHEN DAYOFWEEK(create_time) IN (1, 7) THEN '周末'
        ELSE '工作日'
    END AS 日期类型,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额,
    ROUND(AVG(actual_price), 2) AS 平均客单价,
    ROUND(COUNT(*) / COUNT(DISTINCT DATE(create_time)), 2) AS 日均订单
FROM orders
WHERE status IN ('paid', 'used') AND create_time IS NOT NULL
GROUP BY CASE 
        WHEN DAYOFWEEK(create_time) IN (1, 7) THEN '周末'
        ELSE '工作日'
    END;
" 2>/dev/null

# 淡旺季分析
echo ""
echo "【淡旺季分析】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(create_time, '%Y-%m') AS 月份,
    type AS 产品类型,
    COUNT(*) AS 订单数,
    SUM(actual_price) AS 实收金额
FROM orders
WHERE status IN ('paid', 'used') AND create_time IS NOT NULL
GROUP BY DATE_FORMAT(create_time, '%Y-%m'), type
ORDER BY 月份;
" 2>/dev/null

# 支付时段分布
echo ""
echo "【支付时段分布】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    HOUR(pay_time) AS 小时,
    COUNT(*) AS 支付订单数,
    SUM(actual_price) AS 支付金额
FROM orders
WHERE status IN ('paid', 'used') AND pay_time IS NOT NULL
GROUP BY HOUR(pay_time)
ORDER BY 小时;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    DATE_FORMAT(create_time, '%Y-%m') AS month,
    DATE_FORMAT(create_time, '%Y-%m-%d') AS date,
    DAYOFWEEK(create_time) AS weekday,
    HOUR(create_time) AS hour,
    type,
    COUNT(*) as order_count,
    SUM(actual_price) as total_amount
FROM orders
WHERE status IN ('paid', 'used') AND create_time IS NOT NULL
GROUP BY DATE_FORMAT(create_time, '%Y-%m'), DATE_FORMAT(create_time, '%Y-%m-%d'), DAYOFWEEK(create_time), HOUR(create_time), type
ORDER BY date, hour;
" 2>/dev/null > "$OUTPUT_DIR/order-time-dist.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/order-time-dist.csv"
echo "=============================================="
