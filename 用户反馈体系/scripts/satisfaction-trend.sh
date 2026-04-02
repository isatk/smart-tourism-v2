#!/bin/bash
# satisfaction-trend.sh
# 用户满意度趋势分析脚本
# 执行频率: 每日 08:30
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
LOG_FILE="${OUTPUT_DIR}/logs/satisfaction-trend-${DATE}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# SQL: 满意度月度趋势
SQL_MONTHLY="
SELECT 
  DATE_FORMAT(created_at, '%Y-%m') as month,
  COUNT(*) as total_responses,
  ROUND(AVG(score), 2) as avg_satisfaction,
  SUM(CASE WHEN score >= 4 THEN 1 ELSE 0 END) as promoters,
  SUM(CASE WHEN score = 3 THEN 1 ELSE 0 END) as passives,
  SUM(CASE WHEN score <= 2 THEN 1 ELSE 0 END) as detractors,
  ROUND(SUM(CASE WHEN score >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as promoter_rate,
  ROUND(SUM(CASE WHEN score <= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as detractor_rate
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 6 MONTH)
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;
"

# SQL: 今日满意度
SQL_TODAY="
SELECT 
  COUNT(*) as responses_today,
  ROUND(AVG(score), 2) as avg_today,
  SUM(CASE WHEN score >= 4 THEN 1 ELSE 0 END) as promoters_today,
  SUM(CASE WHEN score <= 2 THEN 1 ELSE 0 END) as detractors_today
FROM feedback_satisfaction
WHERE DATE(created_at) = CURRENT_DATE;
"

# SQL: 按功能模块满意度
SQL_BY_FEATURE="
SELECT 
  feature_module,
  COUNT(*) as responses,
  ROUND(AVG(score), 2) as avg_satisfaction,
  ROUND(SUM(CASE WHEN score >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as promoter_rate,
  ROUND(SUM(CASE WHEN score <= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as detractor_rate
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY feature_module
ORDER BY avg_satisfaction ASC;
"

# SQL: 满意度分布
SQL_DISTRIBUTION="
SELECT 
  score,
  COUNT(*) as count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY score
ORDER BY score;
"

# SQL: 周趋势
SQL_WEEKLY="
SELECT 
  YEAR(created_at) as year,
  WEEK(created_at) as week,
  ROUND(AVG(score), 2) as avg_satisfaction,
  COUNT(*) as responses,
  ROUND(SUM(CASE WHEN score >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as promoter_rate
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 12 WEEK)
GROUP BY YEAR(created_at), WEEK(created_at)
ORDER BY year, week;
"

log "开始执行满意度趋势分析..."

execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 生成报告
REPORT_FILE="${OUTPUT_DIR}/satisfaction-${DATE}.txt"

echo "========================================" > "$REPORT_FILE"
echo "用户满意度趋势报告 - ${DATE}" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【今日概况】" >> "$REPORT_FILE"
execute_sql "$SQL_TODAY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【月度趋势(近6月)】" >> "$REPORT_FILE"
execute_sql "$SQL_MONTHLY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【周趋势(近12周)】" >> "$REPORT_FILE"
execute_sql "$SQL_WEEKLY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【各功能模块满意度(近30日)】" >> "$REPORT_FILE"
execute_sql "$SQL_BY_FEATURE" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【满意度分布(近30日)】" >> "$REPORT_FILE"
execute_sql "$SQL_DISTRIBUTION" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 计算环比
THIS_MONTH_AVG=$(execute_sql "SELECT ROUND(AVG(score), 2) FROM feedback_satisfaction WHERE DATE_FORMAT(created_at, '%Y-%m') = DATE_FORMAT(NOW(), '%Y-%m');")
LAST_MONTH_AVG=$(execute_sql "SELECT ROUND(AVG(score), 2) FROM feedback_satisfaction WHERE DATE_FORMAT(created_at, '%Y-%m') = DATE_FORMAT(DATE_SUB(NOW(), INTERVAL 1 MONTH), '%Y-%m');")

echo "【月度环比】" >> "$REPORT_FILE"
echo "本月平均: ${THIS_MONTH_AVG}, 上月平均: ${LAST_MONTH_AVG}" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "报告生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"

# 输出到控制台
cat "$REPORT_FILE"

# 告警检查
if [ -n "$THIS_MONTH_AVG" ]; then
    if (( $(echo "$THIS_MONTH_AVG < 3.5" | bc -l 2>/dev/null || echo 0) )); then
        log "⚠️ 警告: 满意度低于3.5分, 当前: ${THIS_MONTH_AVG}"
    fi
fi

log "报告已保存到: ${REPORT_FILE}"
log "满意度趋势分析完成"
