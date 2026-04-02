#!/bin/bash
#========================================
# 每周性能巡检 - 表空间增长趋势
# 部署路径: /data/performance/scripts/weekly-db-tablespace.sh
# 执行频率: 每周一 10:00
#========================================

set -e

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="password"
DB_NAME="weiqing"
LOG_DIR="/data/performance/logs"
HISTORY_FILE="${LOG_DIR}/tablespace-history.csv"
OUTPUT_FILE="${LOG_DIR}/tablespace-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析表空间..."

SQL="
SELECT 
    table_name,
    ROUND(data_length / 1024 / 1024, 2) as data_mb,
    ROUND(index_length / 1024 / 1024, 2) as index_mb,
    ROUND((data_length + index_length) / 1024 / 1024, 2) as total_mb,
    table_rows
FROM information_schema.tables
WHERE table_schema = '${DB_NAME}'
  AND table_type = 'BASE TABLE'
ORDER BY total_mb DESC
LIMIT 20;
"

echo "========================================" > ${OUTPUT_FILE}
echo "表空间分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -N -e "${SQL}" >> ${OUTPUT_FILE}

# 记录历史数据
echo "$(date '+%Y-%m-%d'),$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -N -e \
    "SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) FROM information_schema.tables WHERE table_schema='${DB_NAME}';")" >> ${HISTORY_FILE}

TOTAL_SIZE=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -N -e \
    "SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) FROM information_schema.tables WHERE table_schema='${DB_NAME}';")

log "表空间分析完成，当前总大小: ${TOTAL_SIZE}MB"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
