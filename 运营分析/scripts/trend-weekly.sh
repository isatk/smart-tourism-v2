#!/bin/bash
#===========================================================
# 周级趋势分析脚本
# 用途: 最近12周数据
# 执行频率: 每周一凌晨
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 周级趋势分析 ==="
echo "时间: $NOW"
echo "时间区间: 最近12周"
echo ""

printf "  %-15s %10s %12s %10s %10s\n" "周次" "周订单量" "周GMV" "周新增" "周日均DAU"
echo "  ------------------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    CONCAT(YEAR(week_start), '-W', LPAD(WEEKOFYEAR(week_start), 2, '0')), '  ',
    LPAD(COALESCE(oo.week_orders, 0), 10, ' '), '  ',
    LPAD(FORMAT(COALESCE(oo.week_gmv, 0), 0), 12, ' '), '  ',
    LPAD(COALESCE(nu.week_new, 0), 10, ' '), '  ',
    LPAD(COALESCE(ROUND(ua.week_dau / 7), 0), 10, ' ')
  ) as trend_line
FROM (
  SELECT DATE(DATE_SUB(CURDATE(), INTERVAL n WEEK)) as week_start
  FROM (
    SELECT @row := @row + 1 as n FROM 
    (SELECT 0 UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9 UNION SELECT 10 UNION SELECT 11) a,
    (SELECT @row := -1) r
  ) t WHERE n <= 11
) weeks
LEFT JOIN (
  SELECT 
    YEARWEEK(paid_at, 1) as yw,
    SUM(amount) as week_gmv,
    COUNT(*) as week_orders
  FROM orders WHERE status='paid'
  GROUP BY YEARWEEK(paid_at, 1)
) oo ON YEARWEEK(weeks.week_start, 1) = oo.yw
LEFT JOIN (
  SELECT YEARWEEK(created_at, 1) as yw, COUNT(*) as week_new
  FROM users GROUP BY YEARWEEK(created_at, 1)
) nu ON YEARWEEK(weeks.week_start, 1) = nu.yw
LEFT JOIN (
  SELECT YEARWEEK(action_time, 1) as yw, COUNT(DISTINCT user_id) as week_dau
  FROM user_action_log WHERE user_id IS NOT NULL
  GROUP BY YEARWEEK(action_time, 1)
) ua ON YEARWEEK(weeks.week_start, 1) = ua.yw
ORDER BY weeks.week_start DESC;
" 2>/dev/null | sed 's/^/  /'

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/trend}/weekly-$(date '+%Y%W').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{" > "$JSON_FILE"
echo "  \"timestamp\": \"$NOW\"," >> "$JSON_FILE"
echo "  \"section\": \"trend_weekly\"," >> "$JSON_FILE"
echo "  \"data\": [" >> "$JSON_FILE"
echo "  ]" >> "$JSON_FILE"
echo "}" >> "$JSON_FILE"
