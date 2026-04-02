#!/bin/bash
#===========================================================
# 实时收入监控脚本
# 用途: 输出今日实时收入数据
# 执行频率: 每5分钟
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

TODAY=$(date '+%Y-%m-%d')
NOW=$(date '+%Y-%m-%d %H:%M:%S')

# 今日收入
STATS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  COALESCE(SUM(amount), 0) as gmv,
  COUNT(*) as order_count,
  COALESCE(SUM(amount) / COUNT(*), 0) as avg_order_value
FROM orders
WHERE status='paid' AND DATE(paid_at) = CURDATE();
" 2>/dev/null)

if [[ -z "$STATS" ]]; then
  echo "=== 实时收入监控 ==="
  echo "时间: $NOW"
  echo "[警告] 无法连接数据库或暂无数据"
  exit 0
fi

GMV=$(echo "$STATS" | awk '{print $1}')
ORDERS=$(echo "$STATS" | awk '{print $2}')
AOV=$(echo "$STATS" | awk '{print $3}')

# 分时段收入
HOURLY=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  DATE_FORMAT(paid_at, '%H:00') as hour_slot,
  COUNT(*) as orders,
  SUM(amount) as gmv
FROM orders
WHERE status='paid' AND DATE(paid_at) = CURDATE()
GROUP BY hour_slot
ORDER BY hour_slot;
" 2>/dev/null)

# 昨日同期
YEST=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COALESCE(SUM(amount), 0)
FROM orders
WHERE status='paid' AND DATE(paid_at) = DATE_SUB(CURDATE(), INTERVAL 1 DAY);
" 2>/dev/null)

GMV_CHG=0
if [[ $(echo "$YEST > 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
  GMV_CHG=$(echo "scale=1; ($GMV - $YEST) * 100 / $YEST" | bc -l 2>/dev/null || echo "0")
fi

GMV_ARROW="→"
[[ $(echo "$GMV_CHG > 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]] && GMV_ARROW="↑" || { [[ $(echo "$GMV_CHG < 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]] && GMV_ARROW="↓"; }

echo "=== 实时收入监控 ==="
echo "时间: $NOW"
echo "今日GMV: ¥$(printf "%.2f" $GMV) $GMV_ARROW$(printf "%.1f" $GMV_CHG)%"
echo "今日订单: $ORDERS 单"
echo "客单价: ¥$(printf "%.2f" $AOV)"

if [[ -n "$HOURLY" ]]; then
  echo "分时段收入:"
  echo "$HOURLY" | sed 's/^/  /'
fi

# JSON输出
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/realtime}/revenue-${TODAY}.json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
cat > "$JSON_FILE" <<EOF
{
  "timestamp": "$NOW",
  "section": "realtime_revenue",
  "data": {
    "today_gmv": $GMV,
    "today_orders": $ORDERS,
    "avg_order_value": $(printf "%.2f" $AOV),
    "gmv_change_pct": $(printf "%.1f" $GMV_CHG),
    "hourly_breakdown": [$(echo "$HOURLY" | while read h o g; do echo "{\"hour\":\"$h\",\"orders\":$o,\"gmv\":$g}"; done | paste -sd ',' | sed 's/}$/}]/' | sed 's/^/[/')]
  }
}
EOF
