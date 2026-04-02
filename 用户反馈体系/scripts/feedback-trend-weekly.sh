#!/bin/bash
# feedback-trend-weekly.sh
# 周级反馈趋势分析脚本
# 执行频率: 每周一 09:00
# 数据库: weiqing

set -e

# 配置
DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_NAME="weiqing"
DB_USER="root"
DB_PASS=""

# 输出目录
OUTPUT_DIR="/data/feedback/reports"
YEAR=$(date +%Y)
WEEK=$(date +%V)
LOG_FILE="${OUTPUT_DIR}/logs/feedback-trend-weekly-${YEAR}-W${WEEK}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# SQL: 周级趋势
SQL_WEEKLY="
SELECT 
  YEAR(created_at) as year,
  WEEK(created_at) as week,
  DATE(MIN(created_at)) as week_start,
  COUNT(*) as total,
  SUM(CASE WHEN category='bug' THEN 1 ELSE 0 END) as bug_count,
  SUM(CASE WHEN category='feature' THEN 1 ELSE 0 END) as feature_count,
  SUM(CASE WHEN category='complaint' THEN 1 ELSE 0 END) as complaint_count,
  ROUND(COUNT(*) / 7, 1) as avg_daily
FROM feedback
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 12 WEEK)
GROUP BY YEAR(created_at), WEEK(created_at)
ORDER BY year, week;
"

# SQL: 本周概况
SQL_THIS_WEEK="
SELECT 
  COUNT(*) as total_this_week,
  SUM(CASE WHEN category='bug' THEN 1 ELSE 0 END) as bug_this_week,
  SUM(CASE WHEN category='complaint' THEN 1 ELSE 0 END) as complaint_this_week,
  SUM(CASE WHEN status='resolved' THEN 1 ELSE 0 END) as resolved_this_week
FROM feedback
WHERE YEARWEEK(created_at, 1) = YEARWEEK(CURRENT_DATE, 1);
"

# SQL: 上周概况
SQL_LAST_WEEK="
SELECT 
  COUNT(*) as total_last_week,
  SUM(CASE WHEN category='bug' THEN 1 ELSE 0 END) as bug_last_week,
  SUM(CASE WHEN category='complaint' THEN 1 ELSE 0 END) as complaint_last_week
FROM feedback
WHERE YEARWEEK(created_at, 1) = YEARWEEK(DATE_SUB(CURRENT_DATE, INTERVAL 1 WEEK), 1);
"

# SQL: 周满意度趋势
SQL_SATISFACTION_WEEKLY="
SELECT 
  YEAR(created_at) as year,
  WEEK(created_at) as week,
  ROUND(AVG(score), 2) as avg_satisfaction,
  COUNT(*) as responses
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 12 WEEK)
GROUP BY YEAR(created_at), WEEK(created_at)
ORDER BY year, week;
"

log "开始执行周级反馈趋势分析..."

execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 生成报告
REPORT_FILE="${OUTPUT_DIR}/weekly-report-${YEAR}-W${WEEK}.txt"

echo "========================================" > "$REPORT_FILE"
echo "周级反馈趋势报告 - ${YEAR}年第${WEEK}周" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【本周概况】" >> "$REPORT_FILE"
execute_sql "$SQL_THIS_WEEK" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【上周概况】" >> "$REPORT_FILE"
execute_sql "$SQL_LAST_WEEK" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【近12周趋势】" >> "$REPORT_FILE"
execute_sql "$SQL_WEEKLY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【周满意度趋势】" >> "$REPORT_FILE"
execute_sql "$SQL_SATISFACTION_WEEKLY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 周环比分析
THIS_WEEK_TOTAL=$(execute_sql "SELECT COUNT(*) FROM feedback WHERE YEARWEEK(created_at, 1) = YEARWEEK(CURRENT_DATE, 1);")
LAST_WEEK_TOTAL=$(execute_sql "SELECT COUNT(*) FROM feedback WHERE YEARWEEK(created_at, 1) = YEARWEEK(DATE_SUB(CURRENT_DATE, INTERVAL 1 WEEK), 1);")

if [ -n "$LAST_WEEK_TOTAL" ] && [ "$LAST_WEEK_TOTAL" -gt 0 ]; then
    CHANGE=$(echo "scale=1; ($THIS_WEEK_TOTAL - $LAST_WEEK_TOTAL) * 100 / $LAST_WEEK_TOTAL" | bc 2>/dev/null || echo "N/A")
    echo "【周环比】反馈量: ${CHANGE}%" >> "$REPORT_FILE"
fi

echo "" >> "$REPORT_FILE"
echo "报告生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"

# 输出到控制台
cat "$REPORT_FILE"

log "报告已保存到: ${REPORT_FILE}"
log "周级反馈趋势分析完成"
