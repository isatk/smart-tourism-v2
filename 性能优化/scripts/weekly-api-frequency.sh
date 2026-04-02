#!/bin/bash
#========================================
# 每周性能巡检 - API调用频率TOP10
# 部署路径: /data/performance/scripts/weekly-api-frequency.sh
# 执行频率: 每周一 11:30
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/api-frequency-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析API调用频率..."

echo "========================================" > ${OUTPUT_FILE}
echo "API调用频率分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

if [ -f "/var/log/nginx/access.log" ]; then
    echo -e "\n【调用频率TOP10 API】" >> ${OUTPUT_FILE}
    
    # 统计每个API的调用次数
    awk -F'"' '{print $2}' /var/log/nginx/access.log 2>/dev/null | \
        cut -d' ' -f2 | sort | uniq -c | sort -rn | head -10 >> ${OUTPUT_FILE}
    
    # 统计每日请求量
    DAILY_TOTAL=$(wc -l < /var/log/nginx/access.log)
    log "本周总请求数: ${DAILY_TOTAL}"
fi

log "API频率分析完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
