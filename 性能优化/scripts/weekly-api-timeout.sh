#!/bin/bash
#========================================
# 每周性能巡检 - 超时统计
# 部署路径: /data/performance/scripts/weekly-api-timeout.sh
# 执行频率: 每周一 12:30
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/api-timeout-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析超时统计..."

echo "========================================" > ${OUTPUT_FILE}
echo "API超时分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

if [ -f "/var/log/nginx/error.log" ]; then
    TIMEOUT_COUNT=$(grep -cE "timeout|ETIMEDOUT|Connection timed out" /var/log/nginx/error.log 2>/dev/null || echo 0)
    echo "超时次数: ${TIMEOUT_COUNT}" >> ${OUTPUT_FILE}
    
    echo -e "\n【超时详情】" >> ${OUTPUT_FILE}
    grep -E "timeout|ETIMEDOUT" /var/log/nginx/error.log 2>/dev/null | tail -20 >> ${OUTPUT_FILE}
    
    log "超时次数: ${TIMEOUT_COUNT}"
fi

log "超时分析完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
