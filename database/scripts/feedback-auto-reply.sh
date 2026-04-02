#!/bin/bash
# =============================================
# 自动回复脚本 - feedback-auto-reply.sh
# 项目：智慧旅游综合服务平台
# 功能：对反馈自动发送回复消息
# =============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_BASE="http://192.168.1.5:3000"
LOG_DIR="/data/feedback/logs"
QUEUE_DIR="/data/feedback/queue"
REPLY_LOG="/data/feedback/logs/reply_history.log"
LOCK_FILE="/data/feedback/locks/autoreply.lock"

# 处理时间预估
declare -A ESTIMATE_TIME
ESTIMATE_TIME[P0]="2小时内"
ESTIMATE_TIME[P1]="4小时内"
ESTIMATE_TIME[P2]="24小时内"
ESTIMATE_TIME[P3]="3个工作日内"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [AUTO_REPLY] $1" | tee -a "$LOG_DIR/autoreply.log"
}

init() {
    mkdir -p "$LOG_DIR" "$QUEUE_DIR" "/data/feedback/locks"
    log "自动回复脚本初始化"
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

# 获取回复模板
get_confirm_template() {
    local category="$1"
    local priority="$2"
    local feedback_id="$3"
    local estimate="${ESTIMATE_TIME[$priority]}"
    
    case "$category" in
        bug)
            if [ "$priority" = "P0" ]; then
                cat <<EOF
您好！您的Bug报告已收到 🐛

反馈编号：#$feedback_id
问题类型：Bug报告
优先级：$priority
预计处理时间：$estimate

我们的技术团队会立即排查，请保持手机畅通！

如需补充信息，请回复此消息。
EOF
            else
                cat <<EOF
您好！您的Bug报告已收到 🐛

反馈编号：#$feedback_id
问题类型：Bug报告
优先级：$priority
预计处理时间：$estimate

我们的技术团队会尽快排查，感谢您的耐心等待！
EOF
            fi
            ;;
        complaint)
            cat <<EOF
您好！您的反馈已收到，我们高度重视 😔

反馈编号：#$feedback_id
问题类型：投诉反馈
优先级：$priority
预计处理时间：$estimate

我们的客服团队会立即跟进！

给您带来不便，我们深表歉意！
EOF
            ;;
        consult)
            cat <<EOF
您好！咨询已收到 📝

反馈编号：#$feedback_id
预计回复时间：30分钟内

如需紧急帮助，请拨打客服热线：400-XXX-XXXX
EOF
            ;;
        feature|suggestion)
            cat <<EOF
您好！您的建议已收到 💡

反馈编号：#$feedback_id
问题类型：功能建议
优先级：$priority

感谢您为产品优化提出宝贵意见！

如有更多想法，欢迎继续反馈。
EOF
            ;;
        *)
            cat <<EOF
您好！您的反馈已收到 ✅

反馈编号：#$feedback_id
我们会在$estimate内处理，感谢您的耐心等待！
EOF
            ;;
    esac
}

# 获取FAQ回复
get_faq_reply() {
    local content="$1"
    local faq_reply=""
    
    # 注册相关
    if echo "$content" | grep -qiE "注册|新用户|第一次"; then
        faq_reply="📌 新用户注册指引：

1️⃣ 打开微信，搜索「微景旅游」小程序
2️⃣ 点击【我的】→【登录/注册】
3️⃣ 输入手机号，获取验证码
4️⃣ 设置登录密码，完成注册

如有疑问请随时联系我们~"
    # 下单相关
    elif echo "$content" | grep -qiE "下单|预订|怎么买|如何预订"; then
        faq_reply="📌 预订流程指引：

1️⃣ 选择心仪的景区/酒店/门票
2️⃣ 点击【立即预订】
3️⃣ 选择日期、人数
4️⃣ 确认订单信息
5️⃣ 完成支付

支付成功后，您将收到订单确认通知。"
    # 退款相关
    elif echo "$content" | grep -qiE "退款|退钱|怎么退款"; then
        faq_reply="📌 退款政策：

【未使用订单】
🕐 提前24小时取消 → 全额退款
🕐 提前6-24小时 → 退还80%
🕐 提前不足6小时 → 不退还

如有特殊情况请联系客服处理。"
    # 发票相关
    elif echo "$content" | grep -qiE "发票|开发票|报销"; then
        faq_reply="📌 开票指引：

1️⃣ 进入【我的订单】
2️⃣ 选择已完成的订单
3️⃣ 点击【申请发票】
4️⃣ 填写发票信息
5️⃣ 提交后3个工作日内处理

发票将在30天内开具。"
    # 客服相关
    elif echo "$content" | grep -qiE "客服|人工|联系客服|电话"; then
        faq_reply="📌 联系我们：

☎️ 客服热线：400-XXX-XXXX
⏰ 服务时间：08:00 - 22:00
💬 在线客服：小程序内右下角「客服」按钮"
    fi
    
    echo "$faq_reply"
}

# 发送回复
send_reply() {
    local feedback_id="$1"
    local reply_content="$2"
    local reply_type="$3"
    
    # 调用API发送回复
    RESPONSE=$(curl -s -X POST "${API_BASE}/api/feedback/${feedback_id}/reply" \
        -H "Content-Type: application/json" \
        -d "{\"content\":\"$reply_content\",\"type\":\"$reply_type\"}")
    
    if echo "$RESPONSE" | jq -r '.success' 2>/dev/null | grep -q "true"; then
        log "反馈 $feedback_id 回复成功 (类型:$reply_type)"
        return 0
    else
        log "反馈 $feedback_id 回复失败: $RESPONSE"
        return 1
    fi
}

# 记录回复历史
log_reply() {
    local feedback_id="$1"
    local reply_type="$2"
    local category="$3"
    local priority="$4"
    
    echo "$(date '+%Y-%m-%d %H:%M:%S')|$feedback_id|$reply_type|$category|$priority" >> "$REPLY_LOG"
}

# 检查是否需要自动回复
should_auto_reply() {
    local feedback_id="$1"
    
    # 检查是否已回复
    REPLIED=$(curl -s "${API_BASE}/api/feedback/${feedback_id}/status" | jq -r '.auto_reply_sent // false')
    if [ "$REPLIED" = "true" ]; then
        log "反馈 $feedback_id 已发送过自动回复，跳过"
        return 1
    fi
    
    return 0
}

# 处理待回复的反馈
process_pending() {
    log "获取待回复的反馈列表..."
    
    # 从API获取待回复反馈
    PENDING_LIST=$(curl -s -X GET "${API_BASE}/api/feedback/pending?limit=50&needAutoReply=true")
    
    COUNT=$(echo "$PENDING_LIST" | jq -r '.count // 0')
    log "待处理反馈: $COUNT 条"
    
    if [ "$COUNT" -eq 0 ]; then
        return
    fi
    
    echo "$PENDING_LIST" | jq -r '.data[]' | while read -r feedback; do
        feedback_id=$(echo "$feedback" | jq -r '.id')
        content=$(echo "$feedback" | jq -r '.content')
        category=$(echo "$feedback" | jq -r '.category // "suggestion"')
        priority=$(echo "$feedback" | jq -r '.priority // "P3"')
        
        # 先尝试FAQ匹配
        faq_reply=$(get_faq_reply "$content")
        
        if [ -n "$faq_reply" ]; then
            log "反馈 $feedback_id 匹配FAQ规则"
            send_reply "$feedback_id" "$faq_reply" "faq"
            log_reply "$feedback_id" "faq" "$category" "$priority"
        else
            # 发送确认模板
            confirm=$(get_confirm_template "$category" "$priority" "$feedback_id")
            send_reply "$feedback_id" "$confirm" "confirm"
            log_reply "$feedback_id" "confirm" "$category" "$priority"
        fi
        
        # 冷却间隔
        sleep 1
    done
}

# 处理队列文件
process_queue() {
    local queue_files=$(find "$QUEUE_DIR" -type f -name '*.json' 2>/dev/null)
    
    for queue_file in $queue_files; do
        log "处理队列: $queue_file"
        
        while IFS= read -r line; do
            [ -z "$line" ] && continue
            
            feedback_id=$(echo "$line" | jq -r '.id // empty')
            [ -z "$feedback_id" ] || [ "$feedback_id" = "null" ] && continue
            
            content=$(echo "$line" | jq -r '.content // ""')
            category=$(echo "$line" | jq -r '.classified.category // .category // "suggestion"')
            priority=$(echo "$line" | jq -r '.classified.priority // .priority // "P3"')
            
            if should_auto_reply "$feedback_id"; then
                faq_reply=$(get_faq_reply "$content")
                
                if [ -n "$faq_reply" ]; then
                    send_reply "$feedback_id" "$faq_reply" "faq"
                    log_reply "$feedback_id" "faq" "$category" "$priority"
                else
                    confirm=$(get_confirm_template "$category" "$priority" "$feedback_id")
                    send_reply "$feedback_id" "$confirm" "confirm"
                    log_reply "$feedback_id" "confirm" "$category" "$priority"
                fi
            fi
            
        done < "$queue_file"
        
        # 备份已处理文件
        mv "$queue_file" "/data/feedback/processed/$(basename $queue_file)"
    done
}

# 统计
report_stats() {
    log "=== 自动回复统计 ==="
    log "今日回复总数: $(grep "^$(date '+%Y-%m-%d')" "$REPLY_LOG" 2>/dev/null | wc -l)"
    log "按类型统计:"
    grep "^$(date '+%Y-%m-%d')" "$REPLY_LOG" 2>/dev/null | awk -F'|' '{print $3}' | sort | uniq -c
}

main() {
    init
    check_lock
    
    log "========== 开始自动回复 =========="
    
    process_pending
    process_queue
    report_stats
    
    log "========== 自动回复完成 =========="
    
    release_lock
}

trap 'release_lock; exit 0' SIGTERM SIGINT

main "$@"
