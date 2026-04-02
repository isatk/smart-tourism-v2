#!/bin/bash
#===========================================================
# 用户访问路径分析脚本
# 用途: 分析用户在产品内的浏览路径
# 执行频率: 每周
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== 用户访问路径分析 ==="
echo "时间: $NOW"
echo "时间范围: 最近7天"
echo ""

# 检查表是否存在
TABLE_EXISTS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "SHOW TABLES LIKE 'page_views';" 2>/dev/null)

if [[ -z "$TABLE_EXISTS" ]]; then
  echo "[提示] page_views 表不存在或暂无数据，跳过路径分析"
  exit 0
fi

echo "TOP访问路径 (referer → current):"
echo ""

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    RPAD(COALESCE(pv.referer_page, '直接访问'), 20, ' '), ' → ',
    RPAD(pv.current_page, 25, ' '), ' ',
    LPAD(COUNT(*), 6, ' '), '次  ',
    LPAD(COUNT(DISTINCT pv.user_id), 5, ' '), '人'
  ) as path_line
FROM page_views pv
WHERE pv.view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY pv.referer_page, pv.current_page
ORDER BY COUNT(*) DESC
LIMIT 20;
" 2>/dev/null | sed 's/^/  /'

# 页面跳出率
echo ""
echo "页面跳出率 (高→低):"
echo ""

mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT 
  CONCAT(
    RPAD(pv.current_page, 30, ' '), ' ',
    LPAD(COUNT(*), 6, ' '), '访问  ',
    LPAD(SUM(pv.is_exit), 5, ' '), '跳出  ',
    LPAD(ROUND(SUM(pv.is_exit) * 100.0 / COUNT(*), 1), 5, ' '), '%'
  ) as exit_line
FROM page_views pv
WHERE pv.view_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY pv.current_page
HAVING COUNT(*) >= 10
ORDER BY SUM(pv.is_exit) * 1.0 / COUNT(*) DESC
LIMIT 10;
" 2>/dev/null | sed 's/^/  /'

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/user-profile}/path-analysis-$(date '+%Y%m%d').json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
echo "{\"timestamp\":\"$NOW\",\"section\":\"user_path_analysis\",\"data\":{\"note\":\"no data\"}}" > "$JSON_FILE"
