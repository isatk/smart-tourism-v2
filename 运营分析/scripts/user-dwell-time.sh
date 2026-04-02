#!/bin/bash
#===========================================================
# 页面停留时长分析脚本
# 用途: 分析各页面平均停留时长
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 页面停留时长分析 ==="
echo "时间: $NOW"
echo "时间范围: 最近7天"
echo ""

TABLE_EXISTS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SHOW TABLES LIKE 'page_view_log';" 2>/dev/null)

if [[ -z "$TABLE_EXISTS" ]]; then
  echo "[提示] page_view_log 表不存在或暂无数据"
  exit 0
fi

echo "页面停留时长 (长→短):"
printf "  %-30s %8s %10s %10s %8s\n" "页面URL" "访问次数" "平均(秒)" "最长(秒)" "评级"
echo "  ----------------------------------------------------------------"

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    RPAD(COALESCE(page_url, 'unknown'), 30, ' '), ' ',
    LPAD(COUNT(*), 8, ' '), '  ',
    LPAD(ROUND(COALESCE(AVG(TIMESTAMPDIFF(SECOND, entry_time, exit_time)), 0)), 10, ' '), '  ',
    LPAD(ROUND(COALESCE(MAX(TIMESTAMPDIFF(SECOND, entry_time, exit_time)), 0)), 10, ' '), '  '
  ) as dwell_line,
  ROUND(COALESCE(AVG(TIMESTAMPDIFF(SECOND, entry_time, exit_time)), 0)) as avg_sec
FROM page_view_log
WHERE view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY page_url
HAVING COUNT(*) >= 5
ORDER BY avg_sec DESC
LIMIT 15;
" 2>/dev/null | sed 's/^/  /'

echo ""
echo "时长评级标准: <15s=跳出 | 15-60s=普通 | 60-300s=深度 | >300s=异常"

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/dwell-time-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{\"timestamp\":\"$NOW\",\"section\":\"user_dwell_time\",\"data\":{\"note\":\"no data\"}}" > "$JSON_FILE"
