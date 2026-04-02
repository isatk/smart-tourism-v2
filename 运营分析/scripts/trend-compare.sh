#!/bin/bash
#===========================================================
# 同比环比分析脚本
# 用途: 今日vs昨日(环比)、今日vs上周同天(同比)
# 执行频率: 每日早上9点
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 同比环比分析 ==="
echo "时间: $NOW"
echo ""

# 今日数据
TODAY=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  COALESCE(COUNT(DISTINCT ua.user_id), 0) as dau,
  COALESCE(SUM(CASE WHEN o.status='paid' THEN 1 ELSE 0 END), 0) as orders,
  COALESCE(SUM(CASE WHEN o.status='paid' THEN o.amount ELSE 0 END), 0) as gmv,
  COUNT(DISTINCT CASE WHEN DATE(u.created_at)=CURDATE() THEN u.id END) as new_users
FROM user_action_log ua
LEFT JOIN orders o ON ua.user_id = o.user_id AND DATE(o.created_at) = CURDATE()
LEFT JOIN users u ON ua.user_id = u.id AND DATE(u.created_at) = CURDATE()
WHERE DATE(ua.action_time) = CURDATE()
   OR DATE(o.created_at) = CURDATE()
   OR DATE(u.created_at) = CURDATE();
" 2>/dev/null || echo "0 0 0 0")

# 简化：分别查询
TODAY_ORDERS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(*) FROM orders WHERE status='paid' AND DATE(paid_at)=CURDATE();" 2>/dev/null || echo "0")
TODAY_GMV=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COALESCE(SUM(amount),0) FROM orders WHERE status='paid' AND DATE(paid_at)=CURDATE();" 2>/dev/null || echo "0")
TODAY_DAU=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM user_action_log WHERE DATE(action_time)=CURDATE() AND user_id IS NOT NULL;" 2>/dev/null || echo "0")
TODAY_NEW=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(*) FROM users WHERE DATE(created_at)=CURDATE();" 2>/dev/null || echo "0")

# 昨日数据
YEST_ORDERS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(*) FROM orders WHERE status='paid' AND DATE(paid_at)=DATE_SUB(CURDATE(), INTERVAL 1 DAY);" 2>/dev/null || echo "0")
YEST_GMV=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COALESCE(SUM(amount),0) FROM orders WHERE status='paid' AND DATE(paid_at)=DATE_SUB(CURDATE(), INTERVAL 1 DAY);" 2>/dev/null || echo "0")
YEST_DAU=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM user_action_log WHERE DATE(action_time)=DATE_SUB(CURDATE(), INTERVAL 1 DAY) AND user_id IS NOT NULL;" 2>/dev/null || echo "0")

# 上周同天数据
LW_ORDERS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(*) FROM orders WHERE status='paid' AND DATE(paid_at)=DATE_SUB(CURDATE(), INTERVAL 7 DAY);" 2>/dev/null || echo "0")
LW_GMV=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COALESCE(SUM(amount),0) FROM orders WHERE status='paid' AND DATE(paid_at)=DATE_SUB(CURDATE(), INTERVAL 7 DAY);" 2>/dev/null || echo "0")
LW_DAU=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SELECT COUNT(DISTINCT user_id) FROM user_action_log WHERE DATE(action_time)=DATE_SUB(CURDATE(), INTERVAL 7 DAY) AND user_id IS NOT NULL;" 2>/dev/null || echo "0")

# 计算环比(%)
H_ORDERS=$(calc_pct $TODAY_ORDERS $YEST_ORDERS)
H_GMV=$(calc_pct_f $TODAY_GMV $YEST_GMV)
H_DAU=$(calc_pct $TODAY_DAU $YEST_DAU)

# 计算同比(%)
Y_ORDERS=$(calc_pct $TODAY_ORDERS $LW_ORDERS)
Y_GMV=$(calc_pct_f $TODAY_GMV $LW_GMV)
Y_DAU=$(calc_pct $TODAY_DAU $LW_DAU)

echo "┌────────────┬────────────┬────────────┬────────────┐"
echo "│   指标      │   今日     │  环比(昨日) │  同比(上周) │"
echo "├────────────┼────────────┼────────────┼────────────┤"
printf "│ %-10s │ %10s │ %10s │ %10s │\n" "DAU" "$TODAY_DAU" "$(fmt_chg $H_DAU)" "$(fmt_chg $Y_DAU)"
printf "│ %-10s │ %10s │ %10s │ %10s │\n" "订单量" "$TODAY_ORDERS" "$(fmt_chg $H_ORDERS)" "$(fmt_chg $Y_ORDERS)"
printf "│ %-10s │ %9s │ %10s │ %10s │\n" "GMV" "¥$TODAY_GMV" "$(fmt_chg $H_GMV)" "$(fmt_chg $Y_GMV)"
printf "│ %-10s │ %10s │ %10s │ %10s │\n" "新增用户" "$TODAY_NEW" "-" "-"
echo "└────────────┴────────────┴────────────┴────────────┘"

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/trend}/compare-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
cat > "$JSON_FILE" <<EOF
{
  "timestamp": "$NOW",
  "section": "trend_compare",
  "data": {
    "today": {"dau": $TODAY_DAU, "orders": $TODAY_ORDERS, "gmv": $TODAY_GMV, "new_users": $TODAY_NEW},
    "yesterday": {"dau": $YEST_DAU, "orders": $YEST_ORDERS, "gmv": $YEST_GMV},
    "last_week": {"dau": $LW_DAU, "orders": $LW_ORDERS, "gmv": $LW_GMV},
    "mom_change": {"dau": $H_DAU, "orders": $H_ORDERS, "gmv": $H_GMV},
    "yoy_change": {"dau": $Y_DAU, "orders": $Y_ORDERS, "gmv": $Y_GMV}
  }
}
EOF

# 辅助函数
calc_pct() {
  local cur=$1; local prev=$2
  if [[ "$prev" -gt 0 ]]; then
    echo $(( (cur - prev) * 100 / prev ))
  else echo 0; fi
}

calc_pct_f() {
  local cur=$1; local prev=$2
  echo "scale=1; ($cur - $prev) * 100 / if($prev=0,1,$prev)" | bc -l 2>/dev/null || echo "0"
}

fmt_chg() {
  local v=$1
  if [[ $(echo "$v > 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
    echo "↑+$v%"
  elif [[ $(echo "$v < 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
    echo "↓$v%"
  else echo "→0%"; fi
}
