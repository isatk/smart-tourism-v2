#!/bin/bash
#========================================
# 每周性能巡检 - API响应时间TOP10
# 部署路径: /data/performance/scripts/weekly-api-latency.sh
# 执行频率: 每周一 11:00
#========================================

set -e

API_HOST="192.168.1.5"
API_PORT="3000"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/api-latency-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析API响应时间..."

echo "========================================" > ${OUTPUT_FILE}
echo "API响应时间分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 如果有access log，分析最慢的请求
if [ -f "/var/log/nginx/access.log" ]; then
    echo -e "\n【响应时间最长的请求TOP10】" >> ${OUTPUT_FILE}
    
    # 提取响应时间并排序
    awk '{print $NF}' /var/log/nginx/access.log 2>/dev/null | \
        sort -n | tail -10 | while read time; do
        grep " ${time}$" /var/log/nginx/access.log 2>/dev/null | tail -1 >> ${OUTPUT_FILE}
    done
fi

# 常用API健康检查
APIS=(
    "/api/user/info"
    "/api/product/list"
    "/api/order/list"
    "/api/comment/list"
)

echo -e "\n【API健康检查】" >> ${OUTPUT_FILE}
for api in "${APIS[@]}"; do
    RESPONSE=$(curl -o /dev/null -s -w "time:%{time_total}" "http://${API_HOST}:${API_PORT}${api}" 2>/dev/null || echo "time:999")
    TIME_MS=$(echo $RESPONSE | grep -oP 'time:\K[\d.]+')
    echo "${api}: ${TIME_MS}ms" >> ${OUTPUT_FILE}
done

log "API响应时间分析完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
