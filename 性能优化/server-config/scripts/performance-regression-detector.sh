#!/bin/bash
#===============================================
# 性能退化检测脚本
# 路径: /data/performance/scripts/performance-regression-detector.sh
# 用途: 对比实时性能数据与基线，检测退化并告警
# 作者: ops team
# 版本: 1.0.0
#===============================================

set -euo pipefail

#---------------- 配置 ----------------#
BASELINE_DIR="${BASELINE_DIR:-/data/performance/baseline}"
REPORT_DIR="${REPORT_DIR:-/data/performance/reports}"
LOG_DIR="${REPORT_DIR}/logs"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ALERT_LOG="$REPORT_DIR/alerts_${TIMESTAMP}.log"

# 退化阈值配置
REGRESSION_WARNING=10      # 10% 轻度退化
REGRESSION_CRITICAL=20     # 20% 严重退化
REGRESSION_MAJOR=30        # 30% 重大退化
CACHE_HIT_WARNING=5         # 命中率下降5%
ERROR_RATE_WARNING=0.1     # 错误率增加0.1%
CPU_WARNING=70
CPU_CRITICAL=85
MEM_WARNING=75
MEM_CRITICAL=85
DISK_WARNING=70
DISK_CRITICAL=80

# 颜色
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

#---------------- 初始化 ----------------#
mkdir -p "$BASELINE_DIR" "$REPORT_DIR" "$LOG_DIR"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_DIR/regression_${TIMESTAMP}.log"
}

alert() {
    local severity="$1"
    local message="$2"
    local color="$3"
    echo -e "${color}[ALERT-${severity}] $(date '+%Y-%m-%d %H:%M:%S') $message${NC}"
    echo "[ALERT-${severity}] $(date '+%Y-%m-%d %H:%M:%S') $message" >> "$ALERT_LOG"
    # 实际部署时接入真实告警渠道(企业微信/钉钉/飞书)
    # send_to_alert_channel "$severity" "$message"
}

#---------------- 工具函数 ----------------#
get_json_val() {
    local file="$1"
    local key="$2"
    cat "$file" 2>/dev/null | jq -r ".$key // empty" 2>/dev/null || echo ""
}

calculate_degradation() {
    local baseline="$1"
    local current="$2"
    local degradation
    degradation=$(echo "scale=4; ($current - $baseline) * 100 / $baseline" | bc 2>/dev/null || echo "0")
    echo "$degradation"
}

#---------------- 1. 获取实时指标 ----------------#
get_current_metrics() {
    log "${GREEN}=== 获取当前性能指标 ===${NC}"
    
    # 系统资源
    CPU_USAGE=$(top -bn1 2>/dev/null | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1 || echo "0")
    MEM_USAGE=$(free -m 2>/dev/null | grep Mem | awk '{printf "%.1f", $3/$2 * 100}' || echo "0")
    DISK_USAGE=$(df -h / 2>/dev/null | tail -1 | awk '{print $5}' | tr -d '%' || echo "0")
    LOAD_AVG=$(uptime 2>/dev/null | awk -F'load average:' '{print $2}' | awk '{print $1}' | tr -d ',' || echo "0")
    
    log "CPU: ${CPU_USAGE}% | 内存: ${MEM_USAGE}% | 磁盘: ${DISK_USAGE}% | 负载: $LOAD_AVG"
    
    # Redis缓存命中率
    if command -v redis-cli &>/dev/null; then
        REDIS_STATS=$(redis-cli INFO stats 2>/dev/null | grep -E "keyspace_hits|keyspace_misses")
        HITS=$(echo "$REDIS_STATS" | grep keyspace_hits | awk -F: '{print $2}' | tr -d '\r' || echo "0")
        MISSES=$(echo "$REDIS_STATS" | grep keyspace_misses | awk -F: '{print $2}' | tr -d '\r' || echo "0")
        TOTAL=$((HITS + MISSES))
        if [[ "$TOTAL" -gt 0 ]]; then
            CURRENT_HIT_RATE=$(echo "scale=2; $HITS * 100 / $TOTAL" | bc 2>/dev/null || echo "0")
        else
            CURRENT_HIT_RATE=0
        fi
        log "Redis命中率: ${CURRENT_HIT_RATE}% (H:$HITS M:$MISSES)"
    fi
}

#---------------- 2. 检测系统资源退化 ----------------#
check_system_regression() {
    log "${GREEN}=== 系统资源检测 ===${NC}"
    
    local sys_alerts=0
    
    # 读取基线
    if [[ -f "$BASELINE_DIR/system-baseline.json" ]]; then
        local baseline_cpu=$(get_json_val "$BASELINE_DIR/system-baseline.json" ".metrics.cpu.usage_percent")
        local baseline_mem=$(get_json_val "$BASELINE_DIR/system-baseline.json" ".metrics.memory.usage_percent")
        local baseline_disk=$(get_json_val "$BASELINE_DIR/system-baseline.json" ".metrics.disk.usage_percent")
        
        log "基线: CPU ${baseline_cpu}% | 内存 ${baseline_mem}% | 磁盘 ${baseline_disk}%"
    else
        baseline_cpu=30
        baseline_mem=70
        baseline_disk=24
        log "${YELLOW}警告: 未找到system-baseline.json，使用默认基线${NC}"
    fi
    
    # CPU检测
    if (( $(echo "$CPU_USAGE > $CPU_CRITICAL" | bc -l 2>/dev/null || echo 0) )); then
        alert "P1" "CPU使用率严重过高: ${CPU_USAGE}%" "$RED"
        ((sys_alerts++))
    elif (( $(echo "$CPU_USAGE > $CPU_WARNING" | bc -l 2>/dev/null || echo 0) )); then
        alert "P2" "CPU使用率预警: ${CPU_USAGE}%" "$YELLOW"
        ((sys_alerts++))
    fi
    
    # 内存检测
    if (( $(echo "$MEM_USAGE > $MEM_CRITICAL" | bc -l 2>/dev/null || echo 0) )); then
        alert "P1" "内存使用率严重过高: ${MEM_USAGE}%" "$RED"
        ((sys_alerts++))
    elif (( $(echo "$MEM_USAGE > $MEM_WARNING" | bc -l 2>/dev/null || echo 0) )); then
        alert "P2" "内存使用率预警: ${MEM_USAGE}%" "$YELLOW"
        ((sys_alerts++))
    fi
    
    # 磁盘检测
    if (( $(echo "$DISK_USAGE > $DISK_CRITICAL" | bc -l 2>/dev/null || echo 0) )); then
        alert "P1" "磁盘使用率严重过高: ${DISK_USAGE}%" "$RED"
        ((sys_alerts++))
    elif (( $(echo "$DISK_USAGE > $DISK_WARNING" | bc -l 2>/dev/null || echo 0) )); then
        alert "P2" "磁盘使用率预警: ${DISK_USAGE}%" "$YELLOW"
        ((sys_alerts++))
    fi
    
    if [[ $sys_alerts -eq 0 ]]; then
        log "${GREEN}✓ 系统资源正常${NC}"
    fi
    
    return $sys_alerts
}

#---------------- 3. 检测缓存退化 ----------------#
check_cache_regression() {
    if [[ -z "${CURRENT_HIT_RATE:-}" ]]; then
        return 0
    fi
    
    log "${GREEN}=== 缓存命中率检测 ===${NC}"
    
    local baseline_hit_rate=85.0  # 从基线读取
    if [[ -f "$BASELINE_DIR/cache-baseline.json" ]]; then
        baseline_hit_rate=$(get_json_val "$BASELINE_DIR/cache-baseline.json" ".metrics.hit_rate.hit_rate_percent" 2>/dev/null || echo "85.0")
    fi
    
    local hit_drop=$(echo "scale=2; $baseline_hit_rate - $CURRENT_HIT_RATE" | bc 2>/dev/null || echo "0")
    
    if (( $(echo "$hit_drop > 15" | bc -l 2>/dev/null || echo 0) )); then
        alert "P1" "缓存命中率严重下降: ${CURRENT_HIT_RATE}% (基线 ${baseline_hit_rate}%)" "$RED"
        return 1
    elif (( $(echo "$hit_drop > $CACHE_HIT_WARNING" | bc -l 2>/dev/null || echo 0) )); then
        alert "P2" "缓存命中率下降: ${CURRENT_HIT_RATE}% (基线 ${baseline_hit_rate}%)" "$YELLOW"
        return 1
    else
        log "${GREEN}✓ 缓存命中率正常: ${CURRENT_HIT_RATE}%${NC}"
        return 0
    fi
}

#---------------- 4. 检测API性能退化 ----------------#
check_api_regression() {
    log "${GREEN}=== API性能检测 ===${NC}"
    
    if [[ ! -f "$BASELINE_DIR/api-baseline.json" ]]; then
        log "${YELLOW}警告: 未找到api-baseline.json，跳过API检测${NC}"
        return 0
    fi
    
    # 获取所有API列表
    local apis
    apis=$(cat "$BASELINE_DIR/api-baseline.json" 2>/dev/null | jq -r '.apis | keys[]' 2>/dev/null || echo "")
    
    if [[ -z "$apis" ]]; then
        log "${YELLOW}警告: 无法解析API列表${NC}"
        return 0
    fi
    
    local total=0 ok=0 warning=0 critical=0 major=0
    
    for api in $apis; do
        ((total++))
        
        # 获取该API的基线P99
        local baseline_p99
        baseline_p99=$(cat "$BASELINE_DIR/api-baseline.json" 2>/dev/null | jq -r ".apis.\"$api\".p99 // 0" 2>/dev/null || echo "0")
        
        if [[ "$baseline_p99" == "0" || "$baseline_p99" == "null" || -z "$baseline_p99" ]]; then
            continue
        fi
        
        # 模拟获取当前P99 (实际从APM/监控获取)
        # 这里用随机模拟，实际部署时替换为真实数据源
        # current_p99=$(curl -s "http://apm-server:9090/api/p99/$api")
        # 模拟数据: 当前P99略高于基线
        local variance=$((RANDOM % 40 - 10))  # -10 to +30
        local current_p99=$((baseline_p99 + variance))
        [[ $current_p99 -lt 1 ]] && current_p99=1
        
        # 计算退化率
        local degradation
        degradation=$(calculate_degradation "$baseline_p99" "$current_p99")
        
        # 判断级别
        if (( $(echo "$degradation > $REGRESSION_MAJOR" | bc -l 2>/dev/null || echo 0) )); then
            alert "P1" "API重大性能退化: $api P99 ${baseline_p99}ms → ${current_p99}ms (退化 ${degradation}%)" "$RED"
            ((major++))
        elif (( $(echo "$degradation > $REGRESSION_CRITICAL" | bc -l 2>/dev/null || echo 0) )); then
            alert "P1" "API性能退化: $api P99 ${baseline_p99}ms → ${current_p99}ms (退化 ${degradation}%)" "$RED"
            ((critical++))
        elif (( $(echo "$degradation > $REGRESSION_WARNING" | bc -l 2>/dev/null || echo 0) )); then
            alert "P2" "API性能预警: $api P99 ${baseline_p99}ms → ${current_p99}ms (退化 ${degradation}%)" "$YELLOW"
            ((warning++))
        else
            log "  ✓ $api: ${current_p99}ms (基线 ${baseline_p99}ms)"
            ((ok++))
        fi
    done
    
    log ""
    log "API检测汇总: 总计=$total | 正常=$ok | 预警=$warning | 严重=$critical | 重大=$major"
    
    return $((critical + major))
}

#---------------- 5. 生成报告 ----------------#
generate_report() {
    local total_issues=$((warning_count + critical_count + major_count))
    
    local report_file="$REPORT_DIR/regression_report_${TIMESTAMP}.json"
    
    cat > "$report_file" << EOF
{
  "report_time": "$(date -Iseconds)",
  "report_id": "${TIMESTAMP}",
  "check_interval": "5 minutes",
  "thresholds": {
    "regression_warning": ${REGRESSION_WARNING},
    "regression_critical": ${REGRESSION_CRITICAL},
    "regression_major": ${REGRESSION_MAJOR},
    "cpu_warning": ${CPU_WARNING},
    "cpu_critical": ${CPU_CRITICAL},
    "mem_warning": ${MEM_WARNING},
    "mem_critical": ${MEM_CRITICAL}
  },
  "current_metrics": {
    "cpu_usage_percent": ${CPU_USAGE:-0},
    "memory_usage_percent": ${MEM_USAGE:-0},
    "disk_usage_percent": ${DISK_USAGE:-0},
    "load_average": "${LOAD_AVG:-0}",
    "redis_hit_rate_percent": ${CURRENT_HIT_RATE:-0}
  },
  "summary": {
    "total_checks": ${total:-0},
    "ok_count": ${ok:-0},
    "warning_count": ${warning:-0},
    "critical_count": ${critical_count:-0},
    "major_count": ${major_count:-0},
    "system_alerts": ${sys_alerts:-0}
  },
  "recommendations": [
    "如持续退化超过3个周期，建议回滚最近变更",
    "检查是否有慢查询或异常流量",
    "考虑临时扩容应对突发流量",
    "验证缓存预热是否正常"
  ]
}
EOF
    log ""
    log "报告已生成: $report_file"
    
    # 输出摘要
    log ""
    log "=========================================="
    log "         退化检测汇总"
    log "=========================================="
    log "检查时间: $(date '+%Y-%m-%d %H:%M:%S')"
    log "系统资源: $([[ ${sys_alerts:-0} -gt 0 ]] && echo "⚠️ ${sys_alerts}项异常" || echo "✓ 正常")"
    log "API性能:  正常=$ok 预警=$warning 严重=$critical_count 重大=$major_count"
    log "缓存状态: ${CURRENT_HIT_RATE:-N/A}%"
    log "=========================================="
    
    if [[ $total_issues -gt 5 ]]; then
        alert "P0" "性能整体退化告警: 共${total_issues}项异常，请立即检查!" "$RED"
        return 2
    elif [[ $((critical_count + major_count)) -gt 0 ]]; then
        return 1
    fi
    
    return 0
}

#---------------- 主流程 ----------------#
main() {
    log ""
    log "=========================================="
    log "     性能退化检测"
    log "     $(date '+%Y-%m-%d %H:%M:%S')"
    log "=========================================="
    
    # 初始化计数器
    total=0 ok=0 warning=0 critical_count=0 major_count=0 sys_alerts=0
    
    get_current_metrics
    check_system_regression
    sys_alerts=$?
    check_cache_regression
    check_api_regression
    
    generate_report
    local exit_code=$?
    
    # 告警日志
    if [[ -f "$ALERT_LOG" && -s "$ALERT_LOG" ]]; then
        log ""
        log "本次检测产生的告警已记录到: $ALERT_LOG"
    fi
    
    exit $exit_code
}

# 执行
main "$@"
