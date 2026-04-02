#!/bin/bash
#===========================================================
# 价格偏好分析脚本
# 用途: 分析用户的价格区间偏好
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 用户价格偏好分析 ==="
echo "时间: $NOW"
echo "时间范围: 最近30天"
echo ""

printf "  %-15s %8s %12s %8s\n" "价格区间" "订单量" "GMV(¥)" "占比"
echo "  ----------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    RPAD(price_range, 15, ' '), ' ',
    LPAD(cnt, 8, ' '), '  ',
    LPAD(FORMAT(gmv, 0), 12, ' '), '  ',
    LPAD(CONCAT(pct, '%'), 7, ' ')
  ) as price_line
FROM (
  SELECT 
    CASE 
      WHEN amount < 50 THEN '0-50元'
      WHEN amount < 100 THEN '50-100元'
      WHEN amount < 200 THEN '100-200元'
      WHEN amount < 500 THEN '200-500元'
      WHEN amount < 1000 THEN '500-1000元'
      ELSE '1000元+'
    END as price_range,
    COUNT(*) as cnt,
    SUM(amount) as gmv,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as pct
  FROM orders
  WHERE status = 'paid' AND created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  GROUP BY price_range
  ORDER BY FIELD(price_range, '0-50元', '50-100元', '100-200元', '200-500元', '500-1000元', '1000元+')
) t;
" 2>/dev/null | sed 's/^/  /'

echo ""
echo "主力价格带: 占比最高的区间 → 最受用户欢迎"

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/price-preference-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{\"timestamp\":\"$NOW\",\"section\":\"price_preference\",\"data\":{\"note\":\"no data\"}}" > "$JSON_FILE"
