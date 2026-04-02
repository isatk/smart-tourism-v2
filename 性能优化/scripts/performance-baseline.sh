#!/bin/bash
#========================================
# 性能基线 - 建立性能基线脚本
# 部署路径: /data/performance/scripts/performance-baseline.sh
# 执行频率: 首次运行 + 季度更新
#========================================

set -e

LOG_DIR="/data/performance/logs"
BASELINE_FILE="/data/performance/baseline-data.json"
OUTPUT_FILE="${LOG_DIR}/baseline-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始建立性能基线..."

echo "========================================" > ${OUTPUT_FILE}
echo "性能基线建立报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 1. API性能基线
log "1. 建立API性能基线..."
echo -e "\n【API性能基线】" >> ${OUTPUT_FILE}

# API健康检查
APIS=(
    "/api/user/info"
    "/api/product/list"
    "/api/order/list"
)

for api in "${APIS[@]}"; do
    RESPONSE=$(curl -o /dev/null -s -w "time:%{time_total}" "http://192.168.1.5:3000${api}" 2>/dev/null || echo "time:999")
    TIME_MS=$(echo $RESPONSE | grep -oP 'time:\K[\d.]+')
    echo "${api}: ${TIME_MS}ms" >> ${OUTPUT_FILE}
done

# 2. 数据库性能基线
log "2. 建立数据库性能基线..."
echo -e "\n【数据库性能基线】" >> ${OUTPUT_FILE}

SLOW_QUERY_COUNT=$(mysql -h192.168.1.5 -uroot -ppassword -e \
    "SELECT COUNT(*) FROM mysql.slow_log WHERE start_time >= DATE_SUB(NOW(), INTERVAL 7 DAY);" 2>/dev/null | tail -n 1)
echo "周慢查询数: ${SLOW_QUERY_COUNT}" >> ${OUTPUT_FILE}

CONN_USAGE=$(mysql -h192.168.1.5 -uroot -ppassword -e \
    "SHOW STATUS LIKE 'Threads_connected';" 2>/dev/null | awk 'NR==2{print $2}')
MAX_CONN=$(mysql -h192.168.1.5 -uroot -ppassword -e \
    "SHOW VARIABLES LIKE 'max_connections';" 2>/dev/null | awk 'NR==2{print $2}')
CONN_PCT=$(echo "scale=2; $CONN_USAGE * 100 / $MAX_CONN" | bc)
echo "连接使用率: ${CONN_PCT}%" >> ${OUTPUT_FILE}

# 3. Redis性能基线
log "3. 建立Redis性能基线..."
echo -e "\n【Redis性能基线】" >> ${OUTPUT_FILE}

REDIS_STATS=$(redis-cli -h 192.168.1.5 -p 6379 info stats 2>/dev/null)
HITS=$(echo "$REDIS_STATS" | grep keyspace_hits | awk -F: '{print $2}' | tr -d '\r')
MISSES=$(echo "$REDIS_STATS" | grep keyspace_misses | awk -F: '{print $2}' | tr -d '\r')
TOTAL=$((HITS + MISSES))
if [ "$TOTAL" -gt 0 ]; then
    HITRATE=$(echo "scale=4; $HITS * 100 / $TOTAL" | bc)
fi
echo "Redis命中率: ${HITRATE}%" >> ${OUTPUT_FILE}

# 4. 系统资源基线
log "4. 建立系统资源基线..."
echo -e "\n【系统资源基线】" >> ${OUTPUT_FILE}

CPU_USAGE=$(top -bn1 2>/dev/null | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1 || echo "0")
MEM_USAGE=$(free -m 2>/dev/null | awk 'NR==2{printf "%.1f", $3*100/$2}' || echo "0")
DISK_USAGE=$(df -h 2>/dev/null | awk 'NR==2{print $5}' | cut -d'%' -f1 || echo "0")

echo "CPU空闲率: ${CPU_USAGE}%" >> ${OUTPUT_FILE}
echo "内存使用率: ${MEM_USAGE}%" >> ${OUTPUT_FILE}
echo "磁盘使用率: ${DISK_USAGE}%" >> ${OUTPUT_FILE}

# 5. 保存基线JSON
log "5. 保存基线数据..."
cat > ${BASELINE_FILE} << EOF
{
  "established": "$(date '+%Y-%m-%d')",
  "api": {
    "p95_latency_ms": 300,
    "qps": 100,
    "error_rate": 0.005
  },
  "database": {
    "slow_query_count_per_week": ${SLOW_QUERY_COUNT:-0},
    "connection_usage_pct": ${CONN_PCT:-0},
    "cache_hit_rate": ${HITRATE:-0}
  },
  "system": {
    "cpu_idle_pct": ${CPU_USAGE:-0},
    "memory_usage_pct": ${MEM_USAGE:-0},
    "disk_usage_pct": ${DISK_USAGE:-0}
  }
}
EOF

echo "基线文件已保存: ${BASELINE_FILE}" >> ${OUTPUT_FILE}

log "性能基线建立完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
