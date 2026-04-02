#!/bin/bash
#========================================
# 性能退化检测脚本
# 部署路径: /data/performance/scripts/performance-regression.sh
# 执行频率: 每小时
#========================================

set -e

BASELINE_FILE="/data/performance/baseline-data.json"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/regression-$(date +%Y%m%d).log"
ALERT_LOG="/data/performance/logs/alerts.log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

# 加载基线
load_baseline() {
    if [ -f "${BASELINE_FILE}" ]; then
        BASELINE_API_P95=$(cat ${BASELINE_FILE} | grep -oP '"p95_latency_ms":\s*\K[\d.]+' || echo "300")
        BASELINE_ERROR_RATE=$(cat ${BASELINE_FILE} | grep -oP '"error_rate":\s*\K[\d.]+' || echo "0.005")
        BASELINE_SLOW_QUERY=$(cat ${BASELINE_FILE} | grep -oP '"slow_query_count_per_week":\s*\K[\d.]+' || echo "5")
        BASELINE_HITRATE=$(cat ${BASELINE_FILE} | grep -oP '"cache_hit_rate":\s*\K[\d.]+' || echo "90")
    else
        BASELINE_API_P95=300
        BASELINE_ERROR_RATE=0.005
        BASELINE_SLOW_QUERY=5
        BASELINE_HITRATE=90
    fi
}

# 采集当前指标
collect_metrics() {
    # API P95延迟
    RESPONSE=$(curl -o /dev/null -s -w "time:%{time_total}" "http://192.168.1.5:3000/api/user/info" 2>/dev/null || echo "time:999")
    CURRENT_API_P95=$(echo $RESPONSE | grep -oP 'time:\K[\d.]+')
    
    # 错误率
    if [ -f "/var/log/nginx/access.log" ]; then
        TOTAL=$(wc -l < /var/log/nginx/access.log)
        ERRORS=$(grep -cE 'HTTP/1\.[01]" 5[0-9]{2}' /var/log/nginx/access.log 2>/dev/null || echo 0)
        CURRENT_ERROR_RATE=$(echo "scale=4; $ERRORS * 100 / $TOTAL" | bc)
    else
        CURRENT_ERROR_RATE=0
    fi
    
    # 慢查询数
    CURRENT_SLOW_QUERY=$(mysql -h192.168.1.5 -uroot -ppassword -e \
        "SELECT COUNT(*) FROM mysql.slow_log WHERE start_time >= DATE_SUB(NOW(), INTERVAL 1 HOUR);" 2>/dev/null | tail -n 1 || echo 0)
    
    # Redis命中率
    REDIS_STATS=$(redis-cli -h 192.168.1.5 -p 6379 info stats 2>/dev/null)
    HITS=$(echo "$REDIS_STATS" | grep keyspace_hits | awk -F: '{print $2}' | tr -d '\r')
    MISSES=$(echo "$REDIS_STATS" | grep keyspace_misses | awk -F: '{print $2}' | tr -d '\r')
    TOTAL=$((HITS + MISSES))
    if [ "$TOTAL" -gt 0 ]; then
        CURRENT_HITRATE=$(echo "scale=4; $HITS * 100 / $TOTAL" | bc)
    else
        CURRENT_HITRATE=0
    fi
}

# 计算退化率
calculate_degradation() {
    # API延迟退化
    if [ ! -z "$CURRENT_API_P95" ] && [ "$CURRENT_API_P95" -gt 0 ]; then
        API_DEG=$(echo "scale=2; ($CURRENT_API_P95 - $BASELINE_API_P95) * 100 / $BASELINE_API_P95" | bc)
    else
        API_DEG=0
    fi
    
    # 错误率退化
    if [ ! -z "$CURRENT_ERROR_RATE" ]; then
        ERROR_DEG=$(echo "scale=2; ($CURRENT_ERROR_RATE - $BASELINE_ERROR_RATE) * 100 / $BASELINE_ERROR_RATE" | bc)
    else
        ERROR_DEG=0
    fi
    
    # 命中率退化
    if [ ! -z "$CURRENT_HITRATE" ]; then
        HIT_DEG=$(echo "scale=2; ($BASELINE_HITRATE - $CURRENT_HITRATE) * 100 / $BASELINE_HITRATE" | bc)
    else
        HIT_DEG=0
    fi
}

# 发送告警
send_alert() {
    local severity=$1
    local metric=$2
    local degradation=$3
    local current=$4
    local baseline=$5
    
    local msg="[${severity}] ${metric} 退化: ${degradation}%, 当前: ${current}, 基线: ${baseline}"
    echo "$(date '+%Y-%m-%d %H:%M:%S') $msg" >> ${ALERT_LOG}
    log "$msg"
}

# 主流程
main() {
    log "开始性能退化检测..."
    
    load_baseline
    collect_metrics
    calculate_degradation
    
    echo "========================================" > ${OUTPUT_FILE}
    echo "性能退化检测报告 $(date '+%Y-%m-%d %H:%M:%S')" >> ${OUTPUT_FILE}
    echo "========================================" >> ${OUTPUT_FILE}
    
    echo -e "\n【基线数据】" >> ${OUTPUT_FILE}
    echo "API P95: ${BASELINE_API_P95}ms" >> ${OUTPUT_FILE}
    echo "错误率: ${BASELINE_ERROR_RATE}%" >> ${OUTPUT_FILE}
    echo "缓存命中率: ${BASELINE_HITRATE}%" >> ${OUTPUT_FILE}
    
    echo -e "\n【当前数据】" >> ${OUTPUT_FILE}
    echo "API P95: ${CURRENT_API_P95}ms" >> ${OUTPUT_FILE}
    echo "错误率: ${CURRENT_ERROR_RATE}%" >> ${OUTPUT_FILE}
    echo "缓存命中率: ${CURRENT_HITRATE}%" >> ${OUTPUT_FILE}
    
    echo -e "\n【退化分析】" >> ${OUTPUT_FILE}
    echo "API延迟退化: ${API_DEG}%" >> ${OUTPUT_FILE}
    echo "错误率变化: ${ERROR_DEG}%" >> ${OUTPUT_FILE}
    echo "缓存命中率下降: ${HIT_DEG}%" >> ${OUTPUT_FILE}
    
    # 告警判断
    if [ "$(echo "$API_DEG > 20" | bc)" -eq 1 ]; then
        send_alert "WARNING" "API延迟" "${API_DEG}" "${CURRENT_API_P95}ms" "${BASELINE_API_P95}ms"
    fi
    
    if [ "$(echo "$ERROR_DEG > 50" | bc)" -eq 1 ]; then
        send_alert "CRITICAL" "错误率" "${ERROR_DEG}" "${CURRENT_ERROR_RATE}%" "${BASELINE_ERROR_RATE}%"
    fi
    
    if [ "$(echo "$HIT_DEG > 5" | bc)" -eq 1 ]; then
        send_alert "WARNING" "缓存命中率" "${HIT_DEG}" "${CURRENT_HITRATE}%" "${BASELINE_HITRATE}%"
    fi
    
    log "检测完成，报告保存到: ${OUTPUT_FILE}"
}

main "$@"
