#!/bin/bash
#===========================================================
# 预订时间偏好分析脚本
# 用途: 分析用户预订的星期和时段偏好
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 预订时间偏好分析 ==="
echo "时间: $NOW"
echo "时间范围: 最近30天"
echo ""

echo "【星期偏好】"
printf "  %-12s %8s %12s %8s\n" "星期" "订单量" "GMV(¥)" "占比"
echo "  ----------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    RPAD(day_name, 12, ' '), ' ',
    LPAD(cnt, 8, ' '), '  ',
    LPAD(FORMAT(gmv, 0), 12, ' '), '  ',
    LPAD(CONCAT(pct, '%'), 7, ' ')
  ) as line
FROM (
  SELECT 
    DAYNAME(created_at) as day_name,
    COUNT(*) as cnt,
    SUM(amount) as gmv,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as pct
  FROM orders
  WHERE status = 'paid' AND created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  GROUP BY DAYNAME(created_at)
  ORDER BY FIELD(DAYNAME(created_at), 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')
) t;
" 2>/dev/null | sed 's/^/  /'

echo ""
echo "【时段偏好】"
printf "  %-15s %8s %12s %8s\n" "时段" "订单量" "GMV(¥)" "占比"
echo "  ----------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    RPAD(time_slot, 15, ' '), ' ',
    LPAD(cnt, 8, ' '), '  ',
    LPAD(FORMAT(gmv, 0), 12, ' '), '  ',
    LPAD(CONCAT(pct, '%'), 7, ' ')
  ) as line
FROM (
  SELECT 
    CASE 
      WHEN HOUR(created_at) BETWEEN 0 AND 5 THEN '凌晨(0-6点)'
      WHEN HOUR(created_at) BETWEEN 6 AND 11 THEN '上午(6-12点)'
      WHEN HOUR(created_at) BETWEEN 12 AND 17 THEN '下午(12-18点)'
      ELSE '晚上(18-24点)'
    END as time_slot,
    COUNT(*) as cnt,
    SUM(amount) as gmv,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as pct
  FROM orders
  WHERE status = 'paid' AND created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  GROUP BY time_slot
  ORDER BY cnt DESC
) t;
" 2>/dev/null | sed 's/^/  /'

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/booking-time-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{\"timestamp\":\"$NOW\",\"section\":\"booking_time\",\"data\":{\"note\":\"no data\"}}" > "$JSON_FILE"
