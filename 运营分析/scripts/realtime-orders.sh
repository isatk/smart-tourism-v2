#!/bin/bash
#===========================================================
# 实时订单监控脚本
# 用途: 输出今日实时订单数据
# 执行频率: 每5分钟
# 输出: 控制台 + JSON报告
#===========================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../lib/common.sh" 2>/dev/null || source /dev/null

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

TODAY=$(date '+%Y-%m-%d')
YESTERDAY=$(date -d "yesterday" '+%Y-%m-%d')
NOW=$(date '+%Y-%m-%d %H:%M:%S')

# 查询今日各状态订单数
ORDER_STATS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  COALESCE(SUM(CASE WHEN status='paid' THEN 1 ELSE 0 END), 0) as paid,
  COALESCE(SUM(CASE WHEN status='pending' THEN 1 ELSE 0 END), 0) as pending,
  COALESCE(SUM(CASE WHEN status='cancelled' THEN 1 ELSE 0 END), 0) as cancelled,
  COALESCE(SUM(CASE WHEN status='paid' THEN amount ELSE 0 END), 0) as gmv
FROM orders
WHERE DATE(created_at) = CURDATE();
" 2>/dev/null)

if [[ -z "$ORDER_STATS" ]]; then
  echo "=== 实时订单监控 ==="
  echo "时间: $NOW"
  echo "[警告] 无法连接数据库或暂无数据"
  exit 0
fi

PAID=$(echo "$ORDER_STATS" | awk '{print $1}')
PENDING=$(echo "$ORDER_STATS" | awk '{print $2}')
CANCELLED=$(echo "$ORDER_STATS" | awk '{print $3}')
GMV=$(echo "$ORDER_STATS" | awk '{print $4}')
TOTAL=$((PAID + PENDING + CANCELLED))

# 昨日同期对比
YESTERDAY_STATS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COUNT(*), COALESCE(SUM(amount),0)
FROM orders
WHERE DATE(created_at) = DATE_SUB(CURDATE(), INTERVAL 1 DAY) AND status='paid';
" 2>/dev/null)

YESTERDAY_ORDERS=$(echo "$YESTERDAY_STATS" | awk '{print $1}')
YESTERDAY_GMV=$(echo "$YESTERDAY_STATS" | awk '{print $2}')

# 计算变化率
ORDERS_CHG=0
GMV_CHG=0
if [[ "$YESTERDAY_ORDERS" -gt 0 ]]; then
  ORDERS_CHG=$(( (PAID - YESTERDAY_ORDERS) * 100 / YESTERDAY_ORDERS ))
fi
if [[ $(echo "$YESTERDAY_GMV > 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
  GMV_CHG=$(echo "scale=1; ($GMV - $YESTERDAY_GMV) * 100 / $YESTERDAY_GMV" | bc -l 2>/dev/null || echo "0")
fi

ORDERS_ARROW="→"
if [[ $ORDERS_CHG -gt 0 ]]; then ORDERS_ARROW="↑"; elif [[ $ORDERS_CHG -lt 0 ]]; then ORDERS_ARROW="↓"; fi
GMV_ARROW="→"
[[ $(echo "$GMV_CHG > 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]] && GMV_ARROW="↑" || { [[ $(echo "$GMV_CHG < 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]] && GMV_ARROW="↓"; }

# 热卖TOP3
TOP_PRODUCTS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT CONCAT(p.name, ' (', COUNT(o.id), '单)')
FROM orders o
JOIN products p ON o.product_id = p.id
WHERE o.status='paid' AND DATE(o.created_at) = CURDATE()
GROUP BY p.id, p.name
ORDER BY COUNT(o.id) DESC
LIMIT 3;
" 2>/dev/null)

echo "=== 实时订单监控 ==="
echo "时间: $NOW"
echo "今日订单: $PAID $ORDERS_ARROW$((ORDERS_CHG >= 0 ? "+" : "")$ORDERS_CHG)% (较昨日同期)"
echo "今日GMV: ¥$(printf "%.2f" $GMV) $GMV_ARROW$(printf "%.1f" $GMV_CHG)%"
echo "待支付: $PENDING | 已支付: $PAID | 已取消: $CANCELLED"
if [[ -n "$TOP_PRODUCTS" ]]; then
  echo "热卖TOP3:"
  echo "$TOP_PRODUCTS" | cat -n | sed 's/^/  /'
fi

# 输出JSON报告
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/realtime}/orders-${TODAY}.json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
cat > "$JSON_FILE" <<EOF
{
  "timestamp": "$NOW",
  "section": "realtime_orders",
  "data": {
    "today_orders": $PAID,
    "today_gmv": $GMV,
    "paid_orders": $PAID,
    "pending_orders": $PENDING,
    "cancelled_orders": $CANCELLED,
    "orders_change_pct": $ORDERS_CHG,
    "gmv_change_pct": $GMV_CHG,
    "top_products": $(echo "$TOP_PRODUCTS" | jq -R . | jq -s .)
  }
}
EOF
