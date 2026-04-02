#!/bin/bash
#===========================================================
# 流失点识别脚本
# 用途: 识别用户大量流失的关键节点
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 用户流失点识别 ==="
echo "时间: $NOW"
echo "时间范围: 最近7天"
echo ""

TABLE_EXISTS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SHOW TABLES LIKE 'page_view_log';" 2>/dev/null)

if [[ -z "$TABLE_EXISTS" ]]; then
  echo "[提示] page_view_log 表不存在或暂无数据"
  exit 0
fi

echo "高流失率页面 (exit_rate > 40% 需关注):"
echo ""

printf "  %-30s %8s %8s %10s %8s\n" "页面" "访问量" "跳出数" "流失率" "级别"
echo "  ----------------------------------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  page_url,
  visit_count,
  exit_count,
  exit_rate
FROM (
  SELECT 
    page_url,
    COUNT(*) as visit_count,
    SUM(is_exit) as exit_count,
    ROUND(SUM(is_exit) * 100.0 / COUNT(*), 1) as exit_rate
  FROM page_view_log
  WHERE view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
  GROUP BY page_url
) t
WHERE visit_count >= 10
ORDER BY exit_rate DESC
LIMIT 10;
" 2>/dev/null | while read page visits exits rate; do
  LEVEL="正常"
  if [[ $(echo "$rate > 60" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
    LEVEL="🔴严重"
  elif [[ $(echo "$rate > 40" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
    LEVEL="🟡关注"
  fi
  printf "  %-30s %8s %8s %9s%% %8s\n" "$page" "$visits" "$exits" "$rate" "$LEVEL"
done

echo ""
echo "流失率告警阈值: <40%正常 | 40-60%关注 | >60%严重需立即优化"

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/churn-point-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{\"timestamp\":\"$NOW\",\"section\":\"user_churn_point\",\"data\":{\"note\":\"no data\"}}" > "$JSON_FILE"
