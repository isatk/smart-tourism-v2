#!/bin/bash
#===========================================================
# 转化漏斗分析脚本
# 用途: 分析用户从浏览到支付的各环节转化率
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 用户转化漏斗分析 ==="
echo "时间: $NOW"
echo "时间范围: 最近7天"
echo ""

TABLE_EXISTS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SHOW TABLES LIKE 'page_views';" 2>/dev/null)

if [[ -z "$TABLE_EXISTS" ]]; then
  echo "[提示] page_views 表不存在或暂无数据，跳过漏斗分析"
  exit 0
fi

# 各环节用户数
STAGE1=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM page_views WHERE view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) AND page='index';" 2>/dev/null || echo "0")
STAGE2=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM page_views WHERE view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) AND page='detail';" 2>/dev/null || echo "0")
STAGE3=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM page_views WHERE view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) AND page='booking';" 2>/dev/null || echo "0")
STAGE4=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM page_views WHERE view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) AND page='pay_success';" 2>/dev/null || echo "0")
PAID=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM orders WHERE status='paid' AND created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY);" 2>/dev/null || echo "0")

echo "转化漏斗:"
echo ""

funnel_bar() {
  local val=$1; local max=$STAGE1; local width=40
  if [[ "$max" -gt 0 ]]; then
    local bar_width=$(( val * width / max ))
    printf "  %-12s %8s  %-${width}s\n" "$2" "$3" | sed 's/ /█/g'
  fi
}

printf "  %-15s %10s %12s\n" "阶段" "用户数" "转化率"
echo "  -------------------------------------------"
printf "  %-15s %10s %12s\n" "首页访问" "$STAGE1" "100%"
printf "  %-15s %10s %11s%%\n" "景点详情" "$STAGE2" "$(calc_pct $STAGE2 $STAGE1)"
printf "  %-15s %10s %11s%%\n" "预订页" "$STAGE3" "$(calc_pct $STAGE3 $STAGE2)"
printf "  %-15s %10s %11s%%\n" "支付成功页" "$STAGE4" "$(calc_pct $STAGE4 $STAGE3)"
printf "  %-15s %10s %11s%%\n" "实际付款" "$PAID" "$(calc_pct $PAID $STAGE4)"
echo ""
printf "  %-15s %10s\n" "总转化率(首页→付款)" "$(calc_pct $PAID $STAGE1)%"

calc_pct() {
  if [[ "$2" -gt 0 ]]; then
    echo "scale=1; $1 * 100 / $2" | bc -l 2>/dev/null | awk '{printf "%.1f", $1}'
  else echo "0.0"; fi
}

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/funnel-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
cat > "$JSON_FILE" <<EOF
{
  "timestamp": "$NOW",
  "section": "user_funnel",
  "data": {
    "funnel": [
      {"stage": "首页访问", "users": $STAGE1, "conversion_rate": 100},
      {"stage": "景点详情", "users": $STAGE2, "conversion_rate": $(calc_pct $STAGE2 $STAGE1)},
      {"stage": "预订页", "users": $STAGE3, "conversion_rate": $(calc_pct $STAGE3 $STAGE2)},
      {"stage": "支付成功页", "users": $STAGE4, "conversion_rate": $(calc_pct $STAGE4 $STAGE3)},
      {"stage": "实际付款", "users": $PAID, "conversion_rate": $(calc_pct $PAID $STAGE1)}
    ]
  }
}
EOF
