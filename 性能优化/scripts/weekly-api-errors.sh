#!/bin/bash
#========================================
# 每周性能巡检 - API错误率统计
# 部署路径: /data/performance/scripts/weekly-api-errors.sh
# 执行频率: 每周一 12:00
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/api-errors-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析API错误率..."

echo "========================================" > ${OUTPUT_FILE}
echo "API错误率分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

if [ -f "/var/log/nginx/access.log" ]; then
    TOTAL=$(wc -l < /var/log/nginx/access.log)
    
    ERRORS_400=$(grep -cE 'HTTP/1\.[01]" 4[0-9]{2}' /var/log/nginx/access.log 2>/dev/null || echo 0)
    ERRORS_500=$(grep -cE 'HTTP/1\.[01]" 5[0-9]{2}' /var/log/nginx/access.log 2>/dev/null || echo 0)
    
    RATE_400=$(echo "scale=4; $ERRORS_400 * 100 / $TOTAL" | bc)
    RATE_500=$(echo "scale=4; $ERRORS_500 * 100 / $TOTAL" | bc)
    
    echo "总请求数: ${TOTAL}" >> ${OUTPUT_FILE}
    echo "4xx错误: ${ERRORS_400} (${RATE_400}%)" >> ${OUTPUT_FILE}
    echo "5xx错误: ${ERRORS_500} (${RATE_500}%)" >> ${OUTPUT_FILE}
    
    echo -e "\n【5xx错误详情】" >> ${OUTPUT_FILE}
    grep -E 'HTTP/1\.[01]" 5[0-9]{2}' /var/log/nginx/access.log 2>/dev/null | tail -20 >> ${OUTPUT_FILE}
    
    log "4xx错误率: ${RATE_400}%, 5xx错误率: ${RATE_500}%"
    
    # 告警
    if [ "$(echo "$RATE_500 > 1" | bc)" -eq 1 ]; then
        log "警告: 5xx错误率超过1%"
    fi
fi

log "错误率分析完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
