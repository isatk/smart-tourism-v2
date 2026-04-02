#!/bin/bash
#========================================
# 每周性能巡检 - 连接池使用率
# 部署路径: /data/performance/scripts/weekly-db-connections.sh
# 执行频率: 每周一 10:30
#========================================

set -e

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="password"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/db-connections-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析数据库连接..."

echo "========================================" > ${OUTPUT_FILE}
echo "数据库连接分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 当前连接数
CURRENT=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -e "SHOW STATUS LIKE 'Threads_connected';" 2>/dev/null | awk 'NR==2{print $2}')

# 最大使用连接数
MAX_USED=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -e "SHOW STATUS LIKE 'Max_used_connections';" 2>/dev/null | awk 'NR==2{print $2}')

# 最大连接数
MAX_CONN=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -e "SHOW VARIABLES LIKE 'max_connections';" 2>/dev/null | awk 'NR==2{print $2}')

# 计算使用率
if [ ! -z "$MAX_CONN" ] && [ "$MAX_CONN" -gt 0 ]; then
    USAGE_PCT=$(echo "scale=2; $CURRENT * 100 / $MAX_CONN" | bc)
else
    USAGE_PCT=0
fi

echo "当前连接数: ${CURRENT}" >> ${OUTPUT_FILE}
echo "最大使用连接: ${MAX_USED}" >> ${OUTPUT_FILE}
echo "最大连接数: ${MAX_CONN}" >> ${OUTPUT_FILE}
echo "使用率: ${USAGE_PCT}%" >> ${OUTPUT_FILE}

log "当前连接: ${CURRENT}/${MAX_CONN} (${USAGE_PCT}%)"

# 告警
if [ ! -z "$USAGE_PCT" ] && [ "$(echo "$USAGE_PCT > 70" | bc)" -eq 1 ]; then
    log "警告: 连接使用率超过70%"
fi

if [ ! -z "$USAGE_PCT" ] && [ "$(echo "$USAGE_PCT > 85" | bc)" -eq 1 ]; then
    log "紧急: 连接使用率超过85%，需要立即扩容"
fi

exit 0
