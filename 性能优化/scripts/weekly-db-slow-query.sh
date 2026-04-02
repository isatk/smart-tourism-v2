#!/bin/bash
#========================================
# 每周性能巡检 - 慢查询TOP10分析
# 部署路径: /data/performance/scripts/weekly-db-slow-query.sh
# 执行频率: 每周一 09:00
#========================================

set -e

# 配置
DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="password"  # 请修改为实际密码
DB_NAME="weiqing"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/slow-query-$(date +%Y%m%d).log"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# 创建日志目录
mkdir -p ${LOG_DIR}

# 慢查询TOP10
log "${GREEN}开始分析慢查询TOP10...${NC}"

SQL="
SELECT 
    start_time,
    query_time,
    lock_time,
    rows_sent,
    rows_examined,
    LEFT(query, 150) as query_preview,
    db
FROM mysql.slow_log
WHERE start_time >= DATE_SUB(NOW(), INTERVAL 7 DAY)
ORDER BY query_time DESC
LIMIT 10;
"

mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e "${SQL}" 2>/dev/null > ${OUTPUT_FILE}

# 统计分析
TOTAL_SLOW=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e \
    "SELECT COUNT(*) FROM mysql.slow_log WHERE start_time >= DATE_SUB(NOW(), INTERVAL 7 DAY);" 2>/dev/null | tail -n 1)

AVG_TIME=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e \
    "SELECT AVG(query_time) FROM mysql.slow_log WHERE start_time >= DATE_SUB(NOW(), INTERVAL 7 DAY);" 2>/dev/null | tail -n 1)

echo "========================================" >> ${OUTPUT_FILE}
echo "统计摘要 (最近7天)" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}
echo "慢查询总数: ${TOTAL_SLOW}" >> ${OUTPUT_FILE}
echo "平均查询时间: ${AVG_TIME}s" >> ${OUTPUT_FILE}

log "${GREEN}慢查询分析完成，结果保存到: ${OUTPUT_FILE}${NC}"
log "慢查询总数: ${TOTAL_SLOW}, 平均查询时间: ${AVG_TIME}s"

# 告警检查
if [ ! -z "$TOTAL_SLOW" ] && [ "$TOTAL_SLOW" -gt 100 ]; then
    log "${YELLOW}警告: 慢查询数量超过100条，建议优化${NC}"
fi

exit 0
