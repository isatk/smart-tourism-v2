#!/bin/bash
#===============================================
# 容量预测脚本
# 路径: /data/performance/scripts/capacity-forecast.sh
# 用途: 基于历史数据预测资源需求，生成扩容建议
# 作者: ops team
# 版本: 1.0.0
#===============================================

set -euo pipefail

#---------------- 配置 ----------------#
DB_HOST="${DB_HOST:-192.168.1.5}"
DB_NAME="${DB_NAME:-weiqing}"
DB_USER="${DB_USER:-root}"
DB_PASS="${MYSQL_ROOT_PASSWORD:-}"
REPORT_DIR="${REPORT_DIR:-/data/performance/reports}"
LOG_DIR="${REPORT_DIR}/logs"
BASELINE_DIR="${BASELINE_DIR:-/data/performance/baseline}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# 增长系数
DAILY_USER_GROWTH_RATE=0.02    # 日均用户增速 2%
MONTHLY_DATA_GROWTH_RATE=0.15  # 月均数据增速 15%
MONTHLY_TRAFFIC_GROWTH_RATE=0.20 # 月均流量增速 20%

# 颜色
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

#------------ 初始化 ------------#
mkdir -p "$REPORT_DIR" "$LOG_DIR"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_DIR/capacity_forecast_${TIMESTAMP}.log"
}

#------------ SQL查询工具 ------------#
query_db() {
    mysql -h"$DB_HOST" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -sN -e "$1" 2>/dev/null || echo "0"
}

#------------ 1. 用户增长预测 ------------#
forecast_user_growth() {
    log "${GREEN}=== 用户增长预测 ===${NC}"
    
    local current_users
    current_users=$(query_db "SELECT COUNT(*) FROM lh_users;" 2>/dev/null || echo "500")
    
    # 估算日均新增用户
    local daily_new_users
    daily_new_users=$(query_db "
        SELECT COUNT(*) / 30 
        FROM lh_users 
        WHERE create_time >= DATE_SUB(NOW(), INTERVAL 30 DAY);
    " 2>/dev/null | tr -d '\n' || echo "50")
    
    log "当前用户数: $current_users (估算)"
    log "日均新增: ~${daily_new_users} 用户"
    log ""
    log "预测增长模型 (复合增速 ${DAILY_USER_GROWTH_RATE}%/天):"
    
    printf "%-12s %s\n" "时间节点" "预估用户数"
    printf "%-12s %s\n" "------------" "------------"
    
    local days_list=(30 90 180 365)
    for days in "${days_list[@]}"; do
        local projected
        projected=$(echo "scale=0; $current_users * (1 + $DAILY_USER_GROWTH_RATE) ^ $days / 1" | bc 2>/dev/null || echo "N/A")
        local date_target=$(date -d "+${days} days" "+%Y-%m-%d" 2>/dev/null || echo "+${days}d")
        printf "%-12s %s\n" "$date_target" "$projected"
    done
    
    # 输出用于后续处理
    echo "$current_users"
}

#------------ 2. 数据量增长预测 ------------#
forecast_data_growth() {
    local current_size
    current_size=$(mysql -h"$DB_HOST" -u"$DB_USER" -p"$DB_PASS" -sN -e "
        SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) 
        FROM information_schema.tables 
        WHERE table_schema = '$DB_NAME';
    " 2>/dev/null | tr -d '\n' || echo "8.62")
    
    log ""
    log "${GREEN}=== 数据量增长预测 ===${NC}"
    log "当前数据量: ${current_size}MB"
    log "预测增长模型 (月均增速 ${MONTHLY_DATA_GROWTH_RATE}%):"
    
    printf "%-12s %s\n" "时间节点" "预估数据量"
    printf "%-12s %s\n" "------------" "------------"
    
    local months_list=(1 3 6 12)
    for months in "${months_list[@]}"; do
        local projected
        projected=$(echo "scale=2; $current_size * (1 + $MONTHLY_DATA_GROWTH_RATE) ^ $months" | bc 2>/dev/null || echo "N/A")
        local date_target=$(date -d "+$((months * 30)) days" "+%Y-%m-%d" 2>/dev/null || echo "+${months}mo")
        printf "%-12s %s MB\n" "$date_target" "$projected"
    done
    
    echo "$current_size"
}

#------------ 3. 流量增长预测 ------------#
forecast_traffic_growth() {
    local daily_orders
    daily_orders=$(query_db "SELECT COUNT(*) FROM lh_order WHERE create_time >= DATE_SUB(NOW(), INTERVAL 1 DAY);" 2>/dev/null | tr -d '\n' || echo "200")
    
    # 估算日均PV (订单数 * 系数)
    local daily_pv_estimate=$((daily_orders * 15))
    local peak_qps_estimate=$((daily_pv_estimate / 300))  # 假设峰值是平均的300倍/天,均匀分布
    
    log ""
    log "${GREEN}=== 流量增长预测 ===${NC}"
    log "日均订单: $daily_orders"
    log "估算日均PV: ~${daily_pv_estimate}"
    log "估算峰值QPS: ~${peak_qps_estimate}"
    log ""
    log "预测增长模型 (月均增速 ${MONTHLY_TRAFFIC_GROWTH_RATE}%):"
    
    printf "%-12s %s %s %s\n" "时间节点" "日均PV" "峰值QPS" "带宽需求"
    printf "%-12s %s %s %s\n" "------------" "------" "--------" "--------"
    
    local months_list=(1 3 6 12)
    for months in "${months_list[@]}"; do
        local proj_pv proj_qps proj_bw
        proj_pv=$(echo "scale=0; $daily_pv_estimate * (1 + $MONTHLY_TRAFFIC_GROWTH_RATE) ^ $months / 1" | bc 2>/dev/null || echo "N/A")
        proj_qps=$(echo "scale=0; $proj_pv / 300 / 1" | bc 2>/dev/null || echo "N/A")
        proj_bw=$(echo "scale=0; $proj_qps * 100 / 8 / 1" | bc 2>/dev/null || echo "N/A")  # 100KB/请求估算
        local date_target=$(date -d "+$((months * 30)) days" "+%Y-%m-%d" 2>/dev/null || echo "+${months}mo")
        printf "%-12s %s %s %s Mbps\n" "$date_target" "$proj_pv" "$proj_qps" "$proj_bw"
    done
}

#------------ 4. 资源需求建议 ------------#
recommend_resources() {
    local current_users=${1:-500}
    
    log ""
    log "${GREEN}=== 资源需求建议 ===${NC}"
    
    if [[ $current_users -lt 1000 ]]; then
        log "${GREEN}[阶段0 -> 阶段1] 小型规模 (< 1000用户)${NC}"
        echo "建议配置:"
        echo "  应用服务器:  2核4G × 1台 → 2核4G × 2台 + LB"
        echo "  数据库:      2核4G × 1台 → 4核8G × 1台"
        echo "  Redis:       1核2G × 1台 → 2核4G × 1台"
        echo "  预估成本:    +¥300-500/月"
        echo ""
        echo "触发条件: 用户量达到 800-1000"
    elif [[ $current_users -lt 10000 ]]; then
        log "${YELLOW}[阶段1 -> 阶段2] 中型规模 (1000-10000用户)${NC}"
        echo "建议配置:"
        echo "  应用服务器:  2核4G × 2台 → 4核8G × 4台 + LB"
        echo "  数据库:      4核8G × 1台 → 4核8G × 1主2从"
        echo "  Redis:       2核4G × 1台 → 4核8G × 3集群"
        echo "  预估成本:    +¥1500-2500/月"
        echo ""
        echo "触发条件: 用户量达到 8000-10000"
    elif [[ $current_users -lt 50000 ]]; then
        log "${RED}[阶段2 -> 阶段3] 大型规模 (10000-50000用户)${NC}"
        echo "建议配置:"
        echo "  应用服务器:  K8S集群 (8+节点)"
        echo "  数据库:       读写分离集群"
        echo "  Redis:        集群模式"
        echo "  CDN:          接入CDN"
        echo "  预估成本:     +¥5000+/月"
        echo ""
        echo "触发条件: 用户量达到 40000-50000"
    else
        log "${RED}[超大规模] (> 50000用户)${NC}"
        echo "建议配置:"
        echo "  - Kubernetes自动伸缩集群"
        echo "  - 多地域部署"
        echo "  - 数据库分库分表"
        echo "  - Redis集群 + 多级缓存"
        echo "  - 全站CDN"
    fi
}

#------------ 5. 存储扩容预警 ------------#
check_storage() {
    local current_size
    current_size=$(mysql -h"$DB_HOST" -u"$DB_USER" -p"$DB_PASS" -sN -e "
        SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) 
        FROM information_schema.tables 
        WHERE table_schema = '$DB_NAME';
    " 2>/dev/null | tr -d '\n' || echo "8.62")
    
    local disk_total=$(df -BG / 2>/dev/null | tail -1 | awk '{print $2}' | tr -d 'G' || echo "50")
    local disk_used=$(df -BG / 2>/dev/null | tail -1 | awk '{print $3}' | tr -d 'G' || echo "12")
    local disk_available=$(df -BG / 2>/dev/null | tail -1 | awk '{print $4}' | tr -d 'G' || echo "38")
    
    log ""
    log "${GREEN}=== 存储容量预警 ===${NC}"
    log "磁盘总量: ${disk_total}GB | 已用: ${disk_used}GB | 可用: ${disk_available}GB"
    
    # 估算数据多久用完磁盘
    local months_to_fill
    months_to_fill=$(echo "scale=1; $disk_available * 1024 / $current_size / 30 / (1 + $MONTHLY_DATA_GROWTH_RATE) ^ 1" | bc 2>/dev/null || echo "N/A")
    log "按当前增速，数据预计 ${months_to_fill} 个月用完当前可用空间"
    
    if (( $(echo "$months_to_fill < 3" | bc -l 2>/dev/null || echo 0) )); then
        log "${RED}⚠️ 警告: 磁盘空间不足3个月，请尽快规划扩容!${NC}"
    elif (( $(echo "$months_to_fill < 6" | bc -l 2>/dev/null || echo 0) )); then
        log "${YELLOW}⚠️ 注意: 磁盘空间约${months_to_fill}个月后需扩容${NC}"
    else
        log "${GREEN}✓ 磁盘空间充足${NC}"
    fi
}

#------------ 6. 生成JSON报告 ------------#
generate_json_report() {
    local current_users current_size daily_orders
    current_users=$(query_db "SELECT COUNT(*) FROM lh_users;" 2>/dev/null | tr -d '\n' || echo "500")
    current_size=$(mysql -h"$DB_HOST" -u"$DB_USER" -p"$DB_PASS" -sN -e "
        SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) 
        FROM information_schema.tables 
        WHERE table_schema = '$DB_NAME';
    " 2>/dev/null | tr -d '\n' || echo "8.62")
    daily_orders=$(query_db "SELECT COUNT(*) FROM lh_order WHERE create_time >= DATE_SUB(NOW(), INTERVAL 1 DAY);" 2>/dev/null | tr -d '\n' || echo "200")
    
    local report_file="$REPORT_DIR/capacity_forecast_${TIMESTAMP}.json"
    
    cat > "$report_file" << EOF
{
  "report_time": "$(date -Iseconds)",
  "report_id": "${TIMESTAMP}",
  "current_metrics": {
    "users": ${current_users},
    "daily_orders": ${daily_orders},
    "data_size_mb": ${current_size}
  },
  "growth_rates": {
    "daily_user_growth_rate": ${DAILY_USER_GROWTH_RATE},
    "monthly_data_growth_rate": ${MONTHLY_DATA_GROWTH_RATE},
    "monthly_traffic_growth_rate": ${MONTHLY_TRAFFIC_GROWTH_RATE}
  },
  "predictions": {
    "user_30d": $(echo "scale=0; $current_users * (1 + $DAILY_USER_GROWTH_RATE) ^ 30 / 1" | bc 2>/dev/null || echo "0"),
    "user_90d": $(echo "scale=0; $current_users * (1 + $DAILY_USER_GROWTH_RATE) ^ 90 / 1" | bc 2>/dev/null || echo "0"),
    "user_180d": $(echo "scale=0; $current_users * (1 + $DAILY_USER_GROWTH_RATE) ^ 180 / 1" | bc 2>/dev/null || echo "0"),
    "data_3m_mb": $(echo "scale=2; $current_size * (1 + $MONTHLY_DATA_GROWTH_RATE) ^ 3" | bc 2>/dev/null || echo "0"),
    "data_6m_mb": $(echo "scale=2; $current_size * (1 + $MONTHLY_DATA_GROWTH_RATE) ^ 6" | bc 2>/dev/null || echo "0"),
    "data_12m_mb": $(echo "scale=2; $current_size * (1 + $MONTHLY_DATA_GROWTH_RATE) ^ 12" | bc 2>/dev/null || echo "0")
  },
  "recommendations": {
    "current_phase": "$([[ $current_users -lt 1000 ]] && echo "phase_0" || echo "phase_1")",
    "next_phase_threshold": $([[ $current_users -lt 1000 ]] && echo "1000" || echo "10000"),
    "recommended_actions": [
      "阶段一扩容: 应用服务器×2 + 数据库升级",
      "Redis升级到2G以上",
      "完善监控告警体系"
    ]
  }
}
EOF
    log ""
    log "JSON报告已生成: $report_file"
}

#------------ 主流程 ------------#
main() {
    log "=========================================="
    log "     容量预测分析报告"
    log "     服务器: $DB_HOST"
    log "     数据库: $DB_NAME"
    log "     生成时间: $(date '+%Y-%m-%d %H:%M:%S')"
    log "=========================================="
    
    forecast_user_growth
    forecast_data_growth
    forecast_traffic_growth
    
    local current_users
    current_users=$(forecast_user_growth 2>/dev/null | tail -1)
    recommend_resources "${current_users:-500}"
    
    check_storage
    generate_json_report
    
    log ""
    log "=========================================="
    log "     预测完成"
    log "=========================================="
}

main "$@"
