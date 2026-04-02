#!/bin/bash
# improvement-comparison.sh
# 改进前后效果对比脚本
# 执行频率: 每周/每月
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
LOG_FILE="${OUTPUT_DIR}/logs/improvement-comparison-${DATE}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 版本号(从参数获取)
VERSION=${1:-""}

log "开始执行改进效果对比分析..."

# 生成报告
REPORT_FILE="${OUTPUT_DIR}/improvement-comparison-${VERSION:-${DATE}}.txt"

echo "========================================" > "$REPORT_FILE"
echo "改进效果对比报告" >> "$REPORT_FILE"
echo "版本: ${VERSION:-待指定}" >> "$REPORT_FILE"
echo "日期: ${DATE}" >> "$REPORT_FILE"
echo "对比周期: 上线前30天 vs 上线后30天" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 1. 反馈量对比
echo "【1. 反馈量对比】" >> "$REPORT_FILE"
echo "改进前30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as total,
  SUM(CASE WHEN category='bug' THEN 1 ELSE 0 END) as bug,
  SUM(CASE WHEN category='complaint' THEN 1 ELSE 0 END) as complaint
FROM feedback
WHERE created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY);" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "改进后30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as total,
  SUM(CASE WHEN category='bug' THEN 1 ELSE 0 END) as bug,
  SUM(CASE WHEN category='complaint' THEN 1 ELSE 0 END) as complaint
FROM feedback
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 2. 满意度对比
echo "【2. 满意度对比】" >> "$REPORT_FILE"
echo "改进前30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as responses,
  ROUND(AVG(score), 2) as avg_satisfaction,
  ROUND(SUM(CASE WHEN score >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as promoter_rate
FROM feedback_satisfaction
WHERE created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY);" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "改进后30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as responses,
  ROUND(AVG(score), 2) as avg_satisfaction,
  ROUND(SUM(CASE WHEN score >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as promoter_rate
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 3. NPS对比
echo "【3. NPS对比】" >> "$REPORT_FILE"
echo "改进前30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as responses,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score
FROM feedback_satisfaction
WHERE created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY)
  AND score IS NOT NULL;" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "改进后30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as responses,
  ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
         SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
         COUNT(*), 0) as nps_score
FROM feedback_satisfaction
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
  AND score IS NOT NULL;" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 4. 响应时间对比
echo "【4. 反馈处理响应时间对比】" >> "$REPORT_FILE"
echo "改进前30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as total_resolved,
  ROUND(AVG(TIMESTAMPDIFF(HOUR, created_at, updated_at)), 1) as avg_resolution_hours,
  ROUND(AVG(CASE WHEN status='resolved' THEN TIMESTAMPDIFF(HOUR, created_at, resolved_at) END), 1) as avg_closure_hours
FROM feedback
WHERE created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY);" >> "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "改进后30天:" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COUNT(*) as total_resolved,
  ROUND(AVG(TIMESTAMPDIFF(HOUR, created_at, updated_at)), 1) as avg_resolution_hours,
  ROUND(AVG(CASE WHEN status='resolved' THEN TIMESTAMPDIFF(HOUR, created_at, resolved_at) END), 1) as avg_closure_hours
FROM feedback
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 5. 各功能满意度对比
echo "【5. 各功能模块满意度对比】" >> "$REPORT_FILE"
execute_sql "
SELECT 
  COALESCE(feature_module, 'unknown') as module,
  ROUND(AVG(CASE WHEN fs.created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY) THEN fs.score END), 2) as satisfaction_before,
  ROUND(AVG(CASE WHEN fs.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN fs.score END), 2) as satisfaction_after,
  ROUND(AVG(CASE WHEN fs.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN fs.score END) - 
        AVG(CASE WHEN fs.created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY) THEN fs.score END), 2) as change
FROM feedback_satisfaction fs
WHERE fs.created_at >= DATE_SUB(NOW(), INTERVAL 60 DAY)
GROUP BY feature_module
ORDER BY change DESC;" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 6. 总结
echo "【6. 改进效果总结】" >> "$REPORT_FILE"

# 计算变化值
SAT_BEFORE=$(execute_sql "SELECT ROUND(AVG(score), 2) FROM feedback_satisfaction WHERE created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY);" | tail -n 1)
SAT_AFTER=$(execute_sql "SELECT ROUND(AVG(score), 2) FROM feedback_satisfaction WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);" | tail -n 1)

echo "满意度变化: ${SAT_BEFORE} → ${SAT_AFTER}" >> "$REPORT_FILE"

NPS_BEFORE=$(execute_sql "SELECT ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / COUNT(*), 0) FROM feedback_satisfaction WHERE created_at BETWEEN DATE_SUB(NOW(), INTERVAL 60 DAY) AND DATE_SUB(NOW(), INTERVAL 31 DAY) AND score IS NOT NULL;" | tail -n 1)
NPS_AFTER=$(execute_sql "SELECT ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / COUNT(*), 0) FROM feedback_satisfaction WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) AND score IS NOT NULL;" | tail -n 1)

echo "NPS变化: ${NPS_BEFORE} → ${NPS_AFTER}" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 达标评估
echo "【7. 达标评估】" >> "$REPORT_FILE"
echo "| 指标 | 目标 | 改进前 | 改进后 | 达标? |" >> "$REPORT_FILE"
echo "|------|------|--------|--------|-------|" >> "$REPORT_FILE"
echo "| 满意度 | ≥4.0 | ${SAT_BEFORE:-N/A} | ${SAT_AFTER:-N/A} | $([ "$(echo "${SAT_AFTER:-0} >= 4.0" | bc -l 2>/dev/null || echo 0)" -eq 1 ] && echo "✅" || echo "❌") |" >> "$REPORT_FILE"
echo "| NPS | ≥30 | ${NPS_BEFORE:-N/A} | ${NPS_AFTER:-N/A} | $([ "$(echo "${NPS_AFTER:-0} >= 30" | bc -l 2>/dev/null || echo 0)" -eq 1 ] && echo "✅" || echo "❌") |" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "报告生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"

# 输出到控制台
cat "$REPORT_FILE"

log "报告已保存到: ${REPORT_FILE}"
log "改进效果对比分析完成"
