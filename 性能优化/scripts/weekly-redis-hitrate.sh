#!/bin/bash
#========================================
# 每周性能巡检 - Redis命中率分析
# 部署路径: /data/performance/scripts/weekly-redis-hitrate.sh
# 执行频率: 每周一 14:30
#========================================

set -e

REDIS_HOST="192.168.1.5"
REDIS_PORT="6379"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/redis-hitrate-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析Redis命中率..."

echo "========================================" > ${OUTPUT_FILE}
echo "Redis缓存命中率分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 获取Redis统计
STATS=$(redis-cli -h ${REDIS_HOST} -p ${REDIS_PORT} info stats 2>/dev/null)

if [ ! -z "$STATS" ]; then
    HITS=$(echo "$STATS" | grep keyspace_hits | awk -F: '{print $2}' | tr -d '\r')
    MISSES=$(echo "$STATS" | grep keyspace_misses | awk -F: '{print $2}' | tr -d '\r')
    
    TOTAL=$((HITS + MISSES))
    
    if [ "$TOTAL" -gt 0 ]; then
        HIT_RATE=$(echo "scale=4; $HITS * 100 / $TOTAL" | bc)
        HIT_RATE_PCT=$(echo "scale=2; $HIT_RATE" | bc)
    else
        HIT_RATE_PCT=0
    fi
    
    echo "Keyspace Hits: ${HITS}" >> ${OUTPUT_FILE}
    echo "Keyspace Misses: ${MISSES}" >> ${OUTPUT_FILE}
    echo "总操作数: ${TOTAL}" >> ${OUTPUT_FILE}
    echo "命中率: ${HIT_RATE_PCT}%" >> ${OUTPUT_FILE}
    
    log "Redis命中率: ${HIT_RATE_PCT}%"
    
    # 告警
    if [ "$(echo "$HIT_RATE < 80" | bc)" -eq 1 ]; then
        log "警告: Redis命中率低于80%，建议优化缓存策略"
    fi
else
    echo "无法连接到Redis" >> ${OUTPUT_FILE}
    log "错误: 无法连接到Redis"
fi

log "分析完成，报告保存到: ${OUTPUT_FILE}"

exit 0
