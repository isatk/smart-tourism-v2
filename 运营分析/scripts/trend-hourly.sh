#!/bin/bash
#===========================================================
# 小时级趋势分析脚本
# 用途: 最近48小时，每小时一条数据
# 执行频率: 每小时
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 小时级趋势分析 ==="
echo "时间: $NOW"
echo "时间区间: 最近48小时，每小时一条数据"
echo ""

# 每小时订单量和GMV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(DATE_FORMAT(paid_at, '%m-%d %H:00'), '  ',
         LPAD(COUNT(*), 5, ' '), '  ',
         LPAD(FORMAT(SUM(amount), 0), 10, ' '), '  ',
         LPAD(COUNT(DISTINCT user_id), 5, ' ')) as trend_line
FROM orders
WHERE status = 'paid'
  AND paid_at >= DATE_SUB(NOW(), INTERVAL 48 HOUR)
GROUP BY DATE_FORMAT(paid_at, '%Y-%m-%d %H:00')
ORDER BY DATE_FORMAT(paid_at, '%Y-%m-%d %H:00') DESC
LIMIT 24;
" 2>/dev/null | sed 's/^/  /'

echo ""
echo "格式说明: 日期时间  订单量      GMV       DAU"
echo ""

# JSON输出
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/trend}/hourly-$(date '+%Y%m%d%H').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  DATE_FORMAT(paid_at, '%Y-%m-%d %H:00') as hour_slot,
  COUNT(*) as orders,
  ROUND(SUM(amount), 2) as gmv,
  COUNT(DISTINCT user_id) as dau
FROM orders
WHERE status = 'paid'
  AND paid_at >= DATE_SUB(NOW(), INTERVAL 48 HOUR)
GROUP BY hour_slot
ORDER BY hour_slot DESC;
" 2>/dev/null | awk '{print "{\"hour\":\""$1"\",\"orders\":"$2",\"gmv\":"$3",\"dau\":"$4"}"}' > "${JSON_FILE}.tmp"

echo "{" > "$JSON_FILE"
echo "  \"timestamp\": \"$NOW\"," >> "$JSON_FILE"
echo "  \"section\": \"trend_hourly\"," >> "$JSON_FILE"
echo "  \"data\": [" >> "$JSON_FILE"
cat "${JSON_FILE}.tmp" | paste -sd ',' >> "$JSON_FILE"
echo "  ]" >> "$JSON_FILE"
echo "}" >> "$JSON_FILE"
rm -f "${JSON_FILE}.tmp"
