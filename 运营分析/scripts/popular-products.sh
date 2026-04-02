#!/bin/bash
#===========================================================
# 热门产品类型分析脚本
# 用途: 分析各产品类型的销售情况
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 热门产品类型分析 ==="
echo "时间: $NOW"
echo "时间范围: 最近30天"
echo ""

printf "  %-15s %8s %12s %10s %10s\n" "产品类型" "订单量" "GMV(¥)" "平均价(¥)" "占比"
echo "  ------------------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    RPAD(COALESCE(p.category, '其他'), 15, ' '), ' ',
    LPAD(COALESCE(oc.cnt, 0), 8, ' '), '  ',
    LPAD(FORMAT(COALESCE(oc.gmv, 0), 0), 12, ' '), '  ',
    LPAD(FORMAT(COALESCE(oc.avg_price, 0), 0), 10, ' '), '  ',
    LPAD(CONCAT(ROUND(COALESCE(oc.gmv, 0) * 100.0 / tt.total_gmv, 1), '%'), 9, ' ')
  ) as prod_line
FROM (
  SELECT p.category, COUNT(DISTINCT o.id) as cnt, SUM(o.amount) as gmv, SUM(o.amount)/COUNT(*) as avg_price
  FROM products p
  LEFT JOIN orders o ON p.id = o.product_id AND o.status = 'paid' AND o.created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  GROUP BY p.category
) oc,
(SELECT SUM(o.amount) as total_gmv FROM orders o WHERE o.status='paid' AND o.created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) tt
ORDER BY oc.gmv DESC;
" 2>/dev/null | sed 's/^/  /'

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/popular-products-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{\"timestamp\":\"$NOW\",\"section\":\"popular_products\",\"data\":{\"note\":\"no data\"}}" > "$JSON_FILE"
