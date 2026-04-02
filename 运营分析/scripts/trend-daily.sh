#!/bin/bash
#===========================================================
# 日级趋势分析脚本
# 用途: 最近30天每日数据
# 执行频率: 每日凌晨
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 日级趋势分析 ==="
echo "时间: $NOW"
echo "时间区间: 最近30天"
echo ""

# 表头
printf "  %-12s %8s %12s %8s %10s %8s\n" "日期" "DAU" "GMV" "订单量" "客单价" "新增用户"
echo "  ----------------------------------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    dt.day_date, '  ',
    LPAD(COALESCE(ua.dau, 0), 8, ' '), '  ',
    LPAD(FORMAT(COALESCE(oo.gmv, 0), 0), 12, ' '), '  ',
    LPAD(COALESCE(oo.order_count, 0), 8, ' '), '  ',
    LPAD(FORMAT(COALESCE(oo.avg_order, 0), 0), 10, ' '), '  ',
    LPAD(COALESCE(nu.new_users, 0), 8, ' ')
  ) as trend_line
FROM (
  SELECT DATE(DATE_SUB(CURDATE(), INTERVAL n DAY)) as day_date
  FROM (
    SELECT @row := @row + 1 as n FROM 
    (SELECT 0 UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
    (SELECT 0 UNION SELECT 1 UNION SELECT 2) b,
    (SELECT @row := -1) r
  ) t WHERE n <= 29
) dt
LEFT JOIN (
  SELECT DATE(action_time) as d, COUNT(DISTINCT user_id) as dau
  FROM user_action_log WHERE user_id IS NOT NULL
  GROUP BY DATE(action_time)
) ua ON dt.day_date = ua.d
LEFT JOIN (
  SELECT DATE(paid_at) as d,
         SUM(amount) as gmv,
         COUNT(*) as order_count,
         SUM(amount) / COUNT(*) as avg_order
  FROM orders WHERE status='paid'
  GROUP BY DATE(paid_at)
) oo ON dt.day_date = oo.d
LEFT JOIN (
  SELECT DATE(created_at) as d, COUNT(*) as new_users
  FROM users GROUP BY DATE(created_at)
) nu ON dt.day_date = nu.d
ORDER BY dt.day_date DESC;
" 2>/dev/null | sed 's/^/  /'

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/trend}/daily-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  DATE_FORMAT(dt.day_date, '%Y-%m-%d') as day,
  COALESCE(ua.dau, 0) as dau,
  COALESCE(oo.gmv, 0) as gmv,
  COALESCE(oo.order_count, 0) as orders,
  COALESCE(oo.avg_order, 0) as aov,
  COALESCE(nu.new_users, 0) as new_users
FROM (
  SELECT DATE(DATE_SUB(CURDATE(), INTERVAL n DAY)) as day_date
  FROM (
    SELECT @row := @row + 1 as n FROM 
    (SELECT 0 UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
    (SELECT @row := -1) r
  ) t WHERE n <= 29
) dt
LEFT JOIN (
  SELECT DATE(action_time) as d, COUNT(DISTINCT user_id) as dau
  FROM user_action_log WHERE user_id IS NOT NULL
  GROUP BY DATE(action_time)
) ua ON dt.day_date = ua.d
LEFT JOIN (
  SELECT DATE(paid_at) as d, SUM(amount) as gmv, COUNT(*) as order_count, SUM(amount)/COUNT(*) as avg_order
  FROM orders WHERE status='paid' GROUP BY DATE(paid_at)
) oo ON dt.day_date = oo.d
LEFT JOIN (
  SELECT DATE(created_at) as d, COUNT(*) as new_users FROM users GROUP BY DATE(created_at)
) nu ON dt.day_date = nu.d
ORDER BY dt.day_date DESC;
" 2>/dev/null | awk -F'\t' '{print "{\"day\":\""$1"\",\"dau\":"$2",\"gmv\":"$3",\"orders\":"$4",\"aov\":"$5",\"new_users\":"$6"}"}' > "${JSON_FILE}.tmp"

echo "{" > "$JSON_FILE"
echo "  \"timestamp\": \"$NOW\"," >> "$JSON_FILE"
echo "  \"section\": \"trend_daily\"," >> "$JSON_FILE"
echo "  \"data\": [" >> "$JSON_FILE"
cat "${JSON_FILE}.tmp" | paste -sd ',' >> "$JSON_FILE"
echo "  ]" >> "$JSON_FILE"
echo "}" >> "$JSON_FILE"
rm -f "${JSON_FILE}.tmp"
