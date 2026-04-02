#!/bin/bash
#========================================
# 每周性能巡检 - 缓存命中率分析
# 部署路径: /data/performance/scripts/weekly-fe-cache.sh
# 执行频率: 每周一 14:00
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/fe-cache-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析浏览器缓存命中率..."

echo "========================================" > ${OUTPUT_FILE}
echo "浏览器缓存命中率分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# Nginx缓存统计
if [ -f "/var/log/nginx/access.log" ]; then
    echo -e "\n【响应头Cache-Control统计】" >> ${OUTPUT_FILE}
    
    CACHE_HIT=$(grep -cE 'HIT|Cache-Control: public' /var/log/nginx/access.log 2>/dev/null || echo 0)
    CACHE_MISS=$(grep -cE 'MISS|Cache-Control: no-cache' /var/log/nginx/access.log 2>/dev/null || echo 0)
    TOTAL=$((CACHE_HIT + CACHE_MISS))
    
    if [ "$TOTAL" -gt 0 ]; then
        HIT_RATE=$(echo "scale=2; $CACHE_HIT * 100 / $TOTAL" | bc)
    else
        HIT_RATE=0
    fi
    
    echo "缓存命中: ${CACHE_HIT}" >> ${OUTPUT_FILE}
    echo "缓存未命中: ${CACHE_MISS}" >> ${OUTPUT_FILE}
    echo "缓存命中率: ${HIT_RATE}%" >> ${OUTPUT_FILE}
    
    log "浏览器缓存命中率: ${HIT_RATE}%"
fi

log "缓存分析完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
