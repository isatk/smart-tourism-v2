#!/bin/bash
# nps-analysis.sh
# NPS净推荐值分析脚本
# 执行频率: 每日 09:30
# 数据库: wei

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
LOG_FILE="${OUTPUT_DIR}/logs/nps-analysis-${DATE}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# SQL: 整体NPS
SQL_NPS_OVERALL="
SELECT 
  COUNT(*) as total_responses,
  SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) as promoters,
  SUM(CASE WHEN score >= 7 AND score <= 8 THEN 1 ELSE 0 END) as passives,
  SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) as detractors,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score,
  ROUND(SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as promoter_rate,
  ROUND(SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as detractor_rate
FROM feedback_satisfaction
WHERE score IS NOT NULL;
"

# SQL: 今日NPS
SQL_NPS_TODAY="
SELECT 
  COUNT(*) as responses,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_today
FROM feedback_satisfaction
WHERE score IS NOT NULL
  AND DATE(created_at) = CURRENT_DATE;
"

# SQL: 用户类型分布
SQL_USER_DISTRIBUTION="
SELECT 
  CASE 
    WHEN score >= 9 THEN '推荐者(Promoters 9-10分)'
    WHEN score >= 7 THEN '被动者(Passives 7-8分)'
    ELSE '贬损者(Detractors 0-6分)'
  END as user_type,
  COUNT(*) as count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage
FROM feedback_satisfaction
WHERE score IS NOT NULL
  AND created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY user_type;
"

# SQL: 月度NPS趋势
SQL_NPS_MONTHLY="
SELECT 
  DATE_FORMAT(created_at, '%Y-%m') as month,
  COUNT(*) as total,
  SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) as promoters,
  SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) as detractors,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score,
  ROUND(AVG(score), 2) as avg_score
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month;
"

# SQL: 按功能模块NPS
SQL_NPS_BY_FEATURE="
SELECT 
  feature_module,
  COUNT(*) as responses,
  SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) as promoters,
  SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END) as detractors,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score,
  ROUND(AVG(score), 2) as avg_score
FROM feedback_satisfaction
WHERE score IS NOT NULL
  AND created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY feature_module
ORDER BY nps_score ASC;
"

# SQL: 周NPS趋势
SQL_NPS_WEEKLY="
SELECT 
  YEAR(created_at) as year,
  WEEK(created_at) as week,
  COUNT(*) as responses,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score
FROM feedback_satisfaction
WHERE score IS NOT NULL
  AND created_at >= DATE_SUB(NOW(), INTERVAL 12 WEEK)
GROUP BY YEAR(created_at), WEEK(created_at)
ORDER BY year, week;
"

log "开始执行NPS分析..."

execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 生成报告
REPORT_FILE="${OUTPUT_DIR}/nps-report-${DATE}.txt"

echo "========================================" > "$REPORT_FILE"
echo "NPS净推荐值分析报告 - ${DATE}" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【整体NPS】" >> "$REPORT_FILE"
execute_sql "$SQL_NPS_OVERALL" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【今日NPS】" >> "$REPORT_FILE"
execute_sql "$SQL_NPS_TODAY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【用户类型分布(近30日)】" >> "$REPORT_FILE"
execute_sql "$SQL_USER_DISTRIBUTION" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【月度NPS趋势(近12月)】" >> "$REPORT_FILE"
execute_sql "$SQL_NPS_MONTHLY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【周NPS趋势(近12周)】" >> "$REPORT_FILE"
execute_sql "$SQL_NPS_WEEKLY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【各功能模块NPS(近30日)】" >> "$REPORT_FILE"
execute_sql "$SQL_NPS_BY_FEATURE" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# NPS等级评估
NPS_SCORE=$(execute_sql "SELECT ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / COUNT(*), 0) as nps FROM feedback_satisfaction WHERE score IS NOT NULL;" | tail -n +2 | head -n 1)

echo "【NPS等级评估】" >> "$REPORT_FILE"
if [ -n "$NPS_SCORE" ]; then
    if [ "$NPS_SCORE" -ge 70 ]; then
        echo "等级: 卓越 (NPS≥70)" >> "$REPORT_FILE"
        echo "策略: 保持领先,深度挖掘推荐动机" >> "$REPORT_FILE"
    elif [ "$NPS_SCORE" -ge 50 ]; then
        echo "等级: 优秀 (NPS 50-69)" >> "$REPORT_FILE"
        echo "策略: 持续优化,关注边缘用户转化" >> "$REPORT_FILE"
    elif [ "$NPS_SCORE" -ge 30 ]; then
        echo "等级: 良好 (NPS 30-49)" >> "$REPORT_FILE"
        echo "策略: 改进提升,重点改进贬损原因" >> "$REPORT_FILE"
    elif [ "$NPS_SCORE" -ge 0 ]; then
        echo "等级: 一般 (NPS 0-29)" >> "$REPORT_FILE"
        echo "策略: 大幅改进,系统性诊断问题" >> "$REPORT_FILE"
    else
        echo "等级: 危险 (NPS < 0)" >> "$REPORT_FILE"
        echo "策略: 紧急修复,全面复盘产品体验" >> "$REPORT_FILE"
    fi
fi
echo "" >> "$REPORT_FILE"

echo "报告生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"

# 输出到控制台
cat "$REPORT_FILE"

# 告警
if [ -n "$NPS_SCORE" ]; then
    if [ "$NPS_SCORE" -lt 20 ]; then
        log "⚠️ 警告: NPS低于20分, 当前: ${NPS_SCORE}, 需要重点改进"
    fi
fi

log "报告已保存到: ${REPORT_FILE}"
log "NPS分析完成"
