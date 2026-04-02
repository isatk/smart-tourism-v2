#!/bin/bash
# feedback-hot-topics.sh
# 高频问题统计脚本
# 执行频率: 每日 09:00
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
LOG_FILE="${OUTPUT_DIR}/logs/feedback-hot-topics-${DATE}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# SQL: 高频问题TOP20
SQL_HOT_TOPICS="
SELECT 
  keyword,
  COUNT(*) as frequency,
  category,
  ROUND(AVG(satisfaction_score), 1) as avg_satisfaction,
  SUM(CASE WHEN sentiment='negative' THEN 1 ELSE 0 END) as negative_count
FROM feedback
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
  AND keyword IS NOT NULL
  AND keyword != ''
GROUP BY keyword
HAVING COUNT(*) >= 3
ORDER BY frequency DESC
LIMIT 20;
"

# SQL: 按分类统计
SQL_CATEGORY_STATS="
SELECT 
  category,
  COUNT(*) as count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage,
  ROUND(AVG(satisfaction_score), 2) as avg_satisfaction
FROM feedback
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
GROUP BY category
ORDER BY count DESC;
"

# SQL: 新增高频问题(相比上周)
SQL_NEW_HOT_TOPICS="
SELECT 
  keyword,
  COUNT(*) as this_week_count,
  (SELECT COUNT(*) FROM feedback f2 
   WHERE f2.keyword = f.keyword 
   AND f2.created_at BETWEEN DATE_SUB(NOW(), INTERVAL 14 DAY) 
   AND DATE_SUB(NOW(), INTERVAL 7 DAY)) as last_week_count,
  COUNT(*) - (SELECT COUNT(*) FROM feedback f2 
   WHERE f2.keyword = f.keyword 
   AND f2.created_at BETWEEN DATE_SUB(NOW(), INTERVAL 14 DAY) 
   AND DATE_SUB(NOW(), INTERVAL 7 DAY)) as change
FROM feedback f
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
  AND keyword IS NOT NULL
GROUP BY keyword
HAVING COUNT(*) >= 5
ORDER BY change DESC
LIMIT 10;
"

# SQL: 投诉热点
SQL_COMPLAINT_HOTSPOTS="
SELECT 
  complaint_type,
  COUNT(*) as count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage,
  AVG(resolution_time_hours) as avg_resolution_hours,
  SUM(CASE WHEN status='resolved' THEN 1 ELSE 0 END) as resolved_count
FROM feedback
WHERE category = 'complaint'
  AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
GROUP BY complaint_type
ORDER BY count DESC
LIMIT 10;
"

# SQL: 未解决问题
SQL_UNRESOLVED="
SELECT 
  id,
  LEFT(description, 50) as description_preview,
  category,
  complaint_type,
  created_at,
  TIMESTAMPDIFF(HOUR, created_at, NOW()) as pending_hours
FROM feedback
WHERE status IN ('pending', 'processing')
  AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
ORDER BY pending_hours DESC
LIMIT 10;
"

log "开始执行高频问题统计..."

execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 生成报告
REPORT_FILE="${OUTPUT_DIR}/hot-topics-${DATE}.txt"

echo "========================================" > "$REPORT_FILE"
echo "高频问题统计报告 - ${DATE}" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【高频问题TOP20】" >> "$REPORT_FILE"
execute_sql "$SQL_HOT_TOPICS" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【分类统计】" >> "$REPORT_FILE"
execute_sql "$SQL_CATEGORY_STATS" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【新增热点问题】" >> "$REPORT_FILE"
execute_sql "$SQL_NEW_HOT_TOPICS" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【投诉热点TOP10】" >> "$REPORT_FILE"
execute_sql "$SQL_COMPLAINT_HOTSPOTS" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "【紧急未解决问题】" >> "$REPORT_FILE"
execute_sql "$SQL_UNRESOLVED" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "报告生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"

# 输出到控制台
cat "$REPORT_FILE"

# 告警检查
URGENT_COUNT=$(execute_sql "SELECT COUNT(*) FROM feedback WHERE status IN ('pending', 'processing') AND TIMESTAMPDIFF(HOUR, created_at, NOW()) > 24;")

if [ -n "$URGENT_COUNT" ] && [ "$URGENT_COUNT" -gt 0 ]; then
    log "⚠️ 警告: 有 ${URGENT_COUNT} 个反馈超过24小时未处理"
fi

log "报告已保存到: ${REPORT_FILE}"
log "高频问题统计完成"
