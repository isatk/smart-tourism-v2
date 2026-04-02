#!/bin/bash
# feedback-trend-daily.sh
# 每日反馈趋势分析脚本
# 执行频率: 每日 08:00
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
DATE=$(date +%Y-%m-%d)
LOG_FILE="${OUTPUT_DIR}/logs/feedback-trend-daily-${DATE}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# SQL: 每日反馈量趋势
SQL_DAILY="
SELECT 
  DATE(created_at) as date,
  COUNT(*) as total,
  SUM(CASE WHEN category='bug' THEN 1 ELSE 0 END) as bug_count,
  SUM(CASE WHEN category='feature' THEN 1 ELSE 0 END) as feature_count,
  SUM(CASE WHEN category='complaint' THEN 1 ELSE 0 END) as complaint_count,
  SUM(CASE WHEN category='suggestion' THEN 1 ELSE 0 END) as suggestion_count
FROM feedback
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY DATE(created_at)
ORDER BY date;
"

# SQL: 今日概况
SQL_TODAY="
SELECT 
  COUNT(*) as total_today,
  SUM(CASE WHEN category='bug' THEN 1 ELSE 0 END) as bug_today,
  SUM(CASE WHEN category='complaint' THEN 1 ELSE 0 END) as complaint_today,
  SUM(CASE WHEN status='pending' THEN 1 ELSE 0 END) as pending_today,
  SUM(CASE WHEN status='resolved' THEN 1 ELSE 0 END) as resolved_today
FROM feedback
WHERE DATE(created_at) = CURRENT_DATE;
"

# SQL: 今日满意度
SQL_SATISFACTION="
SELECT 
  ROUND(AVG(score), 2) as avg_satisfaction,
  COUNT(*) as responses_today
FROM feedback_satisfaction
WHERE DATE(created_at) = CURRENT_DATE;
"

log "开始执行每日反馈趋势分析..."

# 执行SQL并保存结果
execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 生成报告
REPORT_FILE="${OUTPUT_DIR}/daily-report-${DATE}.txt"

echo "========================================" > "$REPORT_FILE"
echo "每日反馈趋势报告 - ${DATE}" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【今日概况】" >> "$REPORT_FILE"
execute_sql "$SQL_TODAY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【今日满意度】" >> "$REPORT_FILE"
execute_sql "$SQL_SATISFACTION" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【近30天趋势】" >> "$REPORT_FILE"
execute_sql "$SQL_DAILY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 计算环比变化
YESTERDAY_COUNT=$(execute_sql "SELECT COUNT(*) FROM feedback WHERE DATE(created_at) = DATE_SUB(CURRENT_DATE, INTERVAL 1 DAY);")
TODAY_COUNT=$(execute_sql "SELECT COUNT(*) FROM feedback WHERE DATE(created_at) = CURRENT_DATE;")

if [ -n "$YESTERDAY_COUNT" ] && [ "$YESTERDAY_COUNT" -gt 0 ]; then
    CHANGE=$(echo "scale=1; ($TODAY_COUNT - $YESTERDAY_COUNT) * 100 / $YESTERDAY_COUNT" | bc 2>/dev/null || echo "N/A")
    echo "【环比变化】较昨日: ${CHANGE}%" >> "$REPORT_FILE"
else
    echo "【环比变化】昨日数据不可用" >> "$REPORT_FILE"
fi

echo "" >> "$REPORT_FILE"
echo "报告生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"

# 输出到控制台
cat "$REPORT_FILE"

log "报告已保存到: ${REPORT_FILE}"
log "每日反馈趋势分析完成"
