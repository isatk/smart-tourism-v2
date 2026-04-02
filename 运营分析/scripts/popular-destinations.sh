#!/bin/bash
#===========================================================
# 热门目的地分析脚本
# 用途: 分析最受欢迎的目的地
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 热门目的地分析 ==="
echo "时间: $NOW"
echo "时间范围: 最近30天"
echo ""

printf "  %-4s %-15s %-8s %8s %12s %8s\n" "排名" "目的地" "城市" "订单量" "营收(¥)" "浏览量"
echo "  ----------------------------------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    LPAD(@rownum := @rownum + 1, 4, ' '), '  ',
    RPAD(COALESCE(d.name, '未知'), 15, ' '), ' ',
    RPAD(COALESCE(d.city, '未知'), 8, ' '), ' ',
    LPAD(COALESCE(oc.cnt, 0), 8, ' '), '  ',
    LPAD(FORMAT(COALESCE(oc.revenue, 0), 0), 12, ' '), '  ',
    LPAD(COALESCE(vc.views, 0), 8, ' ')
  ) as dest_line
FROM (
  SELECT d.id, d.name, d.city, COUNT(DISTINCT o.id) as cnt, SUM(o.amount) as revenue
  FROM destinations d
  LEFT JOIN orders o ON d.id = o.destination_id AND o.status = 'paid' AND o.created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  GROUP BY d.id, d.name, d.city
  ORDER BY cnt DESC, revenue DESC
  LIMIT 10
) oc
LEFT JOIN (
  SELECT destination_id, COUNT(*) as views
  FROM page_views
  WHERE view_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  GROUP BY destination_id
) vc ON oc.id = vc.destination_id,
(SELECT @rownum := 0) r
ORDER BY oc.cnt DESC;
" 2>/dev/null | sed 's/^/  /'

echo ""
echo "转化率 = 订单量 / 浏览量 × 100%"

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/popular-destinations-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{\"timestamp\":\"$NOW\",\"section\":\"popular_destinations\",\"data\":{\"note\":\"no data\"}}" > "$JSON_FILE"
