#!/bin/bash
#========================================
# 每周性能巡检 - Redis内存使用率
# 部署路径: /data/performance/scripts/weekly-redis-memory.sh
# 执行频率: 每周一 15:00
#========================================

set -e

REDIS_HOST="192.168.1.5"
REDIS_PORT="6379"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/redis-memory-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析Redis内存使用..."

echo "========================================" > ${OUTPUT_FILE}
echo "Redis内存使用分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

MEMORY=$(redis-cli -h ${REDIS_HOST} -p ${REDIS_PORT} info memory 2>/dev/null)

if [ ! -z "$MEMORY" ]; then
    USED=$(echo "$MEMORY" | grep used_memory_human | awk -F: '{print $2}' | tr -d '\r')
    PEAK=$(echo "$MEMORY" | grep used_memory_peak_human | awk -F: '{print $2}' | tr -d '\r')
    FRAG=$(echo "$MEMORY" | grep mem_fragmentation_ratio | awk -F: '{print $2}' | tr -d '\r')
    
    echo "当前内存使用: ${USED}" >> ${OUTPUT_FILE}
    echo "峰值内存使用: ${PEAK}" >> ${OUTPUT_FILE}
    echo "内存碎片率: ${FRAG}" >> ${OUTPUT_FILE}
    
    log "Redis内存: ${USED}, 峰值: ${PEAK}, 碎片率: ${FRAG}"
    
    # 碎片告警
    if [ "$(echo "$FRAG > 1.5" | bc)" -eq 1 ]; then
        log "警告: 内存碎片率超过1.5，建议执行内存整理"
    fi
else
    echo "无法连接到Redis" >> ${OUTPUT_FILE}
    log "错误: 无法连接到Redis"
fi

log "分析完成，报告保存到: ${OUTPUT_FILE}"

exit 0
