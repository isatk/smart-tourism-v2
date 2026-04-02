#!/bin/bash
# =============================================
# 问题处理脚本 - feedback-processor.sh
# 项目：智慧旅游综合服务平台
# 功能：问题分配、升级、处理超时检测
# =============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_BASE="http://192.168.1.5:3000"
LOG_DIR="/data/feedback/logs"
LOCK_FILE="/data/feedback/locks/processor.lock"

# SLA配置（分钟）
SLA_P0_RESPONSE=30
SLA_P0_RESOLUTION=240
SLA_P1_RESPONSE=60
SLA_P1_RESOLUTION=480
SLA_P2_RESPONSE=240
SLA_P2_RESOLUTION=1440
SLA_P3_RESPONSE=1440
SLA_P3_RESOLUTION=4320

# 升级配置
declare -A ESCALATION_TARGET
ESCALATION_TARGET[P0]="tech_lead"
ESCALATION_TARGET[P1]="tech_support"
ESCALATION_TARGET[complaint]="ops_supervisor"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [PROCESSOR] $1" | tee -a "$LOG_DIR/processor.log"
}

init() {
    mkdir -p "$LOG_DIR" "/data/feedback/locks"
    log "问题处理脚本初始化"
}

check_lock() {
    if [ -f "$LOCK_FILE" ]; then
        LOCK_PID=$(cat "$LOCK_FILE")
        if kill -0 "$LOCK_PID" 2>/dev/null; then
            log "上一个进程仍在运行，退出"
            exit 0
        fi
        rm -f "$LOCK_FILE"
    fi
    echo $$ > "$LOCK_FILE"
}

release_lock() {
    rm -f "$LOCK_FILE"
}

# 获取SLA配置
get_sla() {
    local priority="$1"
    local sla_type="$2"  # response 或 resolution
    
    case "$priority" in
        P0)
            [ "$sla_type" = "response" ] && echo "$SLA_P0_RESPONSE" || echo "$SLA_P0_RESOLUTION"
            ;;
        P1)
            [ "$sla_type" = "response" ] && echo "$SLA_P1_RESPONSE" || echo "$SLA_P1_RESOLUTION"
            ;;
        P2)
            [ "$sla_type" = "response" ] && echo "$SLA_P2_RESPONSE" || echo "$SLA_P2_RESOLUTION"
            ;;
        P3)
            [ "$sla_type" = "response" ] && echo "$SLA_P3_RESPONSE" || echo "$SLA_P3_RESOLUTION"
            ;;
    esac
}

# 自动分配处理人
assign_handler() {
    local feedback_id="$1"
    local category="$2"
    local priority="$3"
    
    # 根据分类分配
    local handler=""
    local handler_role=""
    
    case "$category" in
        bug)
            if [ "$priority" = "P0" ] || [ "$priority" = "P1" ]; then
                handler_role="tech_support"
                handler=$(curl -s "${API_BASE}/api/users/available?role=tech_support&limit=1" | jq -r '.[0].name // empty')
            else
                handler_role="backend_dev"
                handler=$(curl -s "${API_BASE}/api/users/available?role=backend_dev&limit=1" | jq -r '.[0].name // empty')
            fi
            ;;
        complaint)
            handler_role="ops"
            handler=$(curl -s "${API_BASE}/api/users/available?role=ops&limit=1" | jq -r '.[0].name // empty')
            ;;
        consult)
            handler_role="customer_service"
            handler=$(curl -s "${API_BASE}/api/users/available?role=customer_service&limit=1" | jq -r '.[0].name // empty')
            ;;
        feature|suggestion)
            handler_role="product_manager"
            handler=$(curl -s "${API_BASE}/api/users/available?role=product_manager&limit=1" | jq -r '.[0].name // empty')
            ;;
        *)
            handler_role="customer_service"
            handler=$(curl -s "${API_BASE}/api/users/available?role=customer_service&limit=1" | jq -r '.[0].name // empty')
            ;;
    esac
    
    # 如果没有可用处理人，使用默认
    [ -z "$handler" ] && handler="待分配"
    [ -z "$handler_role" ] && handler_role="unknown"
    
    # 调用API分配
    curl -s -X PUT "${API_BASE}/api/feedback/${feedback_id}/assign" \
        -H "Content-Type: application/json" \
        -d "{\"handler\":\"$handler\",\"role\":\"$handler_role\"}" > /dev/null
    
    log "反馈 $feedback_id 已分配给 $handler ($handler_role)"
    echo "$handler"
}

# 检查超时并升级
check_sla_timeout() {
    log "检查SLA超时..."
    
    # 获取所有pending和processing状态的反馈
    FEEDBACKS=$(curl -s "${API_BASE}/api/feedback/active?limit=100")
    COUNT=$(echo "$FEEDBACKS" | jq -r '.count // 0')
    
    if [ "$COUNT" -eq 0 ]; then
        log "无待处理反馈"
        return
    fi
    
    log "检查 $COUNT 条反馈的SLA状态..."
    
    echo "$FEEDBACKS" | jq -r '.data[]' | while read -r feedback; do
        feedback_id=$(echo "$feedback" | jq -r '.id')
        priority=$(echo "$feedback" | jq -r '.priority // "P3"')
        status=$(echo "$feedback" | jq -r '.status // "pending"')
        created_at=$(echo "$feedback" | jq -r '.created_at')
        response_time_minutes=$(echo "$feedback" | jq -r '.response_time_minutes // 0')
        
        # 计算已过时间
        created_ts=$(date -d "$created_at" +%s 2>/dev/null || echo $(date +%s))
        now_ts=$(date +%s)
        elapsed_minutes=$(( (now_ts - created_ts) / 60 ))
        
        # SLA阈值
        sla_response=$(get_sla "$priority" "response")
        sla_resolution=$(get_sla "$priority" "resolution")
        
        # 检查响应超时
        if [ "$status" = "pending" ] && [ "$elapsed_minutes" -gt "$sla_response" ]; then
            log "反馈 $feedback_id 响应超时 (已过${elapsed_minutes}分钟, SLA:${sla_response}分钟)"
            
            # 发送升级通知
            escalate "$feedback_id" "response_timeout" "$priority"
        fi
        
        # 检查处理超时
        if [ "$status" = "processing" ] && [ "$elapsed_minutes" -gt "$sla_resolution" ]; then
            log "反馈 $feedback_id 处理超时 (已过${elapsed_minutes}分钟, SLA:${sla_resolution}分钟)"
            
            escalate "$feedback_id" "resolution_timeout" "$priority"
        fi
    done
}

# 升级处理
escalate() {
    local feedback_id="$1"
    local reason="$2"
    local priority="$3"
    
    # 获取升级目标
    local escalation_target="${ESCALATION_TARGET[$priority]}"
    [ -z "$escalation_target" ] && escalation_target="supervisor"
    
    # 记录升级历史
    escalation_record=$(cat <<EOF
{
  "timestamp": "$(date '+%Y-%m-%d %H:%M:%S')",
  "reason": "$reason",
  "target": "$escalation_target"
}
EOF
)
    
    # 调用API升级
    RESPONSE=$(curl -s -X POST "${API_BASE}/api/feedback/${feedback_id}/escalate" \
        -H "Content-Type: application/json" \
        -d "{\"target\":\"$escalation_target\",\"reason\":\"$reason\",\"record\":$escalation_record}")
    
    if echo "$RESPONSE" | jq -r '.success' 2>/dev/null | grep -q "true"; then
        log "反馈 $feedback_id 已升级至 $escalation_target (原因:$reason)"
        
        # 发送钉钉/短信通知
        send_escalation_notification "$feedback_id" "$escalation_target" "$reason"
    else
        log "反馈 $feedback_id 升级失败: $RESPONSE"
    fi
}

# 发送升级通知
send_escalation_notification() {
    local feedback_id="$1"
    local target="$2"
    local reason="$3"
    
    # 钉钉通知（需要配置钉钉webhook）
    if [ -n "$DINGTALK_WEBHOOK" ]; then
        message="【反馈升级告警】

反馈编号：#$feedback_id
升级目标：$target
升级原因：$reason
时间：$(date '+%Y-%m-%d %H:%M:%S')

请相关人员及时处理！"
        
        curl -s -X POST "$DINGTALK_WEBHOOK" \
            -H "Content-Type: application/json" \
            -d "{\"msgtype\":\"text\",\"text\":{\"content\":\"$message\"}}" > /dev/null
    fi
}

# 处理未分配的反馈
assign_pending() {
    log "检查未分配的反馈..."
    
    UNASSIGNED=$(curl -s "${API_BASE}/api/feedback/unassigned?limit=50")
    COUNT=$(echo "$UNASSIGNED" | jq -r '.count // 0')
    
    if [ "$COUNT" -eq 0 ]; then
        return
    fi
    
    log "发现 $COUNT 条未分配反馈"
    
    echo "$UNASSIGNED" | jq -r '.data[]' | while read -r feedback; do
        feedback_id=$(echo "$feedback" | jq -r '.id')
        category=$(echo "$feedback" | jq -r '.category // "suggestion"')
        priority=$(echo "$feedback" | jq -r '.priority // "P3"')
        
        assign_handler "$feedback_id" "$category" "$priority"
        
        sleep 0.5
    done
}

# 更新处理状态
update_processing_status() {
    # 获取已分配但状态仍为pending的反馈
    PROCESSING_NEEDED=$(curl -s "${API_BASE}/api/feedback/assignedPending?limit=50")
    COUNT=$(echo "$PROCESSING_NEEDED" | jq -r '.count // 0')
    
    if [ "$COUNT" -eq 0 ]; then
        return
    fi
    
    echo "$PROCESSING_NEEDED" | jq -r '.data[]' | while read -r feedback; do
        feedback_id=$(echo "$feedback" | jq -r '.id')
        
        # 更新状态为processing
        curl -s -X PUT "${API_BASE}/api/feedback/${feedback_id}/status" \
            -H "Content-Type: application/json" \
            -d '{"status":"processing","processing_start_at":"'"$(date '+%Y-%m-%d %H:%M:%S')"'"}' > /dev/null
        
        log "反馈 $feedback_id 状态更新为处理中"
    done
}

# 统计报表
report_stats() {
    log "=== 问题处理统计 ==="
    
    STATS=$(curl -s "${API_BASE}/api/feedback/stats/today")
    
    log "今日反馈总数: $(echo "$STATS" | jq -r '.total // 0')"
    log "待处理: $(echo "$STATS" | jq -r '.pending // 0')"
    log "处理中: $(echo "$STATS" | jq -r '.processing // 0')"
    log "已解决: $(echo "$STATS" | jq -r '.resolved // 0')"
    log "升级次数: $(echo "$STATS" | jq -r '.escalations // 0')"
    
    # 按优先级统计
    log "按优先级:"
    echo "$STATS" | jq -r '.by_priority[] | "  \(.priority): \(.count)条 (超时:\(.timeout)条)"'
}

main() {
    init
    check_lock
    
    log "========== 开始问题处理 =========="
    
    # 1. 分配未分配的反馈
    assign_pending
    
    # 2. 更新处理状态
    update_processing_status
    
    # 3. 检查SLA超时
    check_sla_timeout
    
    # 4. 生成统计报表
    report_stats
    
    log "========== 问题处理完成 =========="
    
    release_lock
}

trap 'release_lock; exit 0' SIGTERM SIGINT

main "$@"
