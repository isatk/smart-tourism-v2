#!/bin/bash
#========================================
# 每周性能巡检 - Redis过期Key统计
# 部署路径: /data/performance/scripts/weekly-redis-expired.sh
# 执行频率: 每周一 15:30
#========================================

set -e

REDIS_HOST="192.168.1.5"
REDIS_PORT="6379"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/redis-expired-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析Redis过期Key..."

echo "========================================" > ${OUTPUT_FILE}
echo "Redis过期Key分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

KEYSPACE=$(redis-cli -h ${REDIS_HOST} -p ${REDIS_PORT} info keyspace 2>/dev/null)

if [ ! -z "$KEYSPACE" ]; then
    echo "$KEYSPACE" >> ${OUTPUT_FILE}
    log "过期Key分析完成"
else
    echo "无法连接到Redis" >> ${OUTPUT_FILE}
    log "错误: 无法连接到Redis"
fi

# 统计大Key
echo -e "\n【大Key统计（内存>10MB）】" >> ${OUTPUT_FILE}
redis-cli -h ${REDIS_HOST} -p ${REDIS_PORT} --bigkeys 2>/dev/null | head -20 >> ${OUTPUT_FILE}

log "分析完成，报告保存到: ${OUTPUT_FILE}"

exit 0
