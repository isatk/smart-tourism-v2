#!/bin/bash
# =============================================
# 进度通知脚本 - feedback-notifier.sh
# 项目：智慧旅游综合服务平台
# 功能：发送状态变更通知、满意度回访
# =============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_BASE="http://192.168.1.5:3000"
LOG_DIR="/data/feedback/logs"
LOCK_FILE="/data/feedback/locks/notifier.lock"

# 通知配置
NOTIFY_CHANNELS="miniprogram,dingtalk,sms"
DINGTALK_WEBHOOK="${DINGTALK_WEBHOOK:-}"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [NOTIFIER] $1" | tee -a "$LOG_DIR/notifier.log"
}

init() {
    mkdir -p "$LOG_DIR" "/data/feedback/locks"
    log "通知脚本初始化"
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

# 发送小程序通知
notify_miniprogram() {
    local feedback_id="$1"
    local template_id="$2"
    local content="$3"
    
    RESPONSE=$(curl -s -X POST "${API_BASE}/api/notification/send" \
        -H "Content-Type: application/json" \
        -d "{
            \"feedback_id\": \"$feedback_id\",
            \"channel\": \"miniprogram\",
            \"template_id\": \"$template_id\",
            \"content\": \"$content\"
        }")
    
    if echo "$RESPONSE" | jq -r '.success' 2>/dev/null | grep -q "true"; then
        log "小程序通知发送成功: $feedback_id"
        return 0
    else
        log "小程序通知发送失败: $feedback_id"
        return 1
    fi
}

# 发送钉钉通知
notify_dingtalk() {
    local title="$1"
    local message="$2"
    
    if [ -z "$DINGTALK_WEBHOOK" ]; then
        log "钉钉webhook未配置，跳过通知"
        return 1
    fi
    
    RESPONSE=$(curl -s -X POST "$DINGTALK_WEBHOOK" \
        -H "Content-Type: application/json" \
        -d "{
            \"msgtype\": \"markdown\",
            \"markdown\": {
                \"title\": \"$title\",
                \"text\": \"$message\"
            }
        }")
    
    if echo "$RESPONSE" | jq -r '.errcode' 2>/dev/null | grep -q "0"; then
        log "钉钉通知发送成功"
        return 0
    else
        log "钉钉通知发送失败: $RESPONSE"
        return 1
    fi
}

# 发送短信通知
notify_sms() {
    local phone="$1"
    local content="$2"
    
    # 这里需要对接短信网关
    # 示例：阿里云短信、腾讯云短信
    log "短信通知 [$phone]: $content"
    return 0
}

# 状态变更通知
notify_status_change() {
    log "检查状态变更通知..."
    
    # 获取最近状态变更的反馈
    CHANGED=$(curl -s "${API_BASE}/api/feedback/statusChanged?limit=50&since=24h")
    COUNT=$(echo "$CHANGED" | jq -r '.count // 0')
    
    if [ "$COUNT" -eq 0 ]; then
        return
    fi
    
    log "发现 $COUNT 条状态变更"
    
    echo "$CHANGED" | jq -r '.data[]' | while read -r feedback; do
        feedback_id=$(echo "$feedback" | jq -r '.id')
        user_id=$(echo "$feedback" | jq -r '.user_id')
        status=$(echo "$feedback" | jq -r '.status')
        handler=$(echo "$feedback" | jq -r '.handler_name // "处理人员"')
        resolution_summary=$(echo "$feedback" | jq -r '.resolution_summary // ""')
        
        # 根据状态发送不同通知
        case "$status" in
            processing)
                content="📢 您的反馈已开始处理

反馈编号：#$feedback_id
当前状态：处理中 🛠️
处理人员：$handler

我们正在积极处理中，请耐心等待。"
                notify_miniprogram "$feedback_id" "status_processing" "$content"
                ;;
            resolved)
                content="✅ 您反馈的问题已解决

反馈编号：#$feedback_id
处理结果：${resolution_summary:-已处理完成}

如仍有疑问请回复此消息。
如满意请对我们的服务评分："
                notify_miniprogram "$feedback_id" "status_resolved" "$content"
                
                # 触发满意度回访
                trigger_satisfaction_survey "$feedback_id" "$user_id"
                ;;
            closed)
                content="📋 您的反馈已关闭

反馈编号：#$feedback_id
感谢您的反馈，祝您生活愉快！🎉"
                notify_miniprogram "$feedback_id" "status_closed" "$content"
                ;;
            need_more_info)
                content="📝 请补充信息

反馈编号：#$feedback_id
状态：需要更多信息 ℹ️

我们需要在您方便的时候补充一些信息，请尽快回复！"
                notify_miniprogram "$feedback_id" "need_more_info" "$content"
                ;;
        esac
        
        sleep 1
    done
}

# 触发满意度调查
trigger_satisfaction_survey() {
    local feedback_id="$1"
    local user_id="$2"
    
    log "触发满意度调查: $feedback_id"
    
    # 创建满意度评价记录
    RESPONSE=$(curl -s -X POST "${API_BASE}/api/feedback/${feedback_id}/satisfaction" \
        -H "Content-Type: application/json" \
        -d "{\"user_id\":\"$user_id\"}")
    
    if echo "$RESPONSE" | jq -r '.success' 2>/dev/null | grep -q "true"; then
        log "满意度调查记录创建成功: $feedback_id"
    fi
}

# 满意度回访提醒
send_satisfaction_reminder() {
    log "检查满意度回访提醒..."
    
    # 获取待评价且超过24小时未评价的反馈
    REMIND=$(curl -s "${API_BASE}/api/feedback/satisfactionPending?hours=24&limit=30")
    COUNT=$(echo "$REMIND" | jq -r '.count // 0')
    
    if [ "$COUNT" -eq 0 ]; then
        return
    fi
    
    log "发现 $COUNT 条待提醒的评价")
    
    echo "$REMIND" | jq -r '.data[]' | while read -r item; do
        feedback_id=$(echo "$item" | jq -r '.feedback_id')
        reminder_count=$(echo "$item" | jq -r '.reminder_count // 0')
        
        # 最多提醒3次
        if [ "$reminder_count" -lt 3 ]; then
            content="📋 请评价我们的服务

反馈编号：#$feedback_id
问题已解决，请对我们的处理结果评分~

您的反馈是我们改进的动力！"
            
            notify_miniprogram "$feedback_id" "satisfaction_reminder" "$content"
            
            # 更新提醒次数
            curl -s -X PUT "${API_BASE}/api/feedback/${feedback_id}/satisfaction/reminder" > /dev/null
            
            log "已发送第$((reminder_count+1))次满意度提醒: $feedback_id"
        fi
    done
}

# 每日汇总报告
send_daily_summary() {
    local report_date=$(date -d "yesterday" '+%Y-%m-%d')
    log "发送每日汇总报告: $report_date"
    
    # 获取统计数据
    STATS=$(curl -s "${API_BASE}/api/feedback/stats/daily?date=${report_date}")
    
    total=$(echo "$STATS" | jq -r '.total // 0')
    pending=$(echo "$STATS" | jq -r '.pending // 0')
    resolved=$(echo "$STATS" | jq -r '.resolved // 0')
    avg_response=$(echo "$STATS" | jq -r '.avg_response_minutes // 0')
    avg_resolution=$(echo "$STATS" | jq -r '.avg_resolution_minutes // 0')
    satisfaction=$(echo "$STATS" | jq -r '.avg_satisfaction // 0')
    
    # 钉钉通知
    if [ -n "$DINGTALK_WEBHOOK" ]; then
        message="📊 **用户反馈日报** ($report_date)

**整体数据**
- 反馈总数：$total
- 待处理：$pending
- 已解决：$resolved

**时效指标**
- 平均响应时间：${avg_response}分钟
- 平均处理时间：${avg_resolution}分钟

**满意度**
- 平均评分：${satisfaction}/5.0

---
*由自动化系统发送*"
        
        notify_dingtalk "用户反馈日报 $report_date" "$message"
    fi
}

# 低满意度告警
check_low_satisfaction() {
    log "检查低满意度告警..."
    
    # 获取最近的低满意度评价
    LOW_SAT=$(curl -s "${API_BASE}/api/feedback/lowSatisfaction?threshold=3&limit=10")
    COUNT=$(echo "$LOW_SAT" | jq -r '.count // 0')
    
    if [ "$COUNT" -eq 0 ]; then
        return
    fi
    
    log "发现 $COUNT 条低满意度评价")
    
    # 汇总告警
    message="🚨 **低满意度告警**

检测到以下反馈评分低于3分：

"
    
    echo "$LOW_SAT" | jq -r '.data[]' | while read -r item; do
        feedback_id=$(echo "$item" | jq -r '.feedback_id')
        score=$(echo "$item" | jq -r '.score')
        comment=$(echo "$item" | jq -r '.comment // "无"')
        
        message="${message}• #$feedback_id (评分:$score) - ${comment:0:50}\n"
    done
    
    message="${message}\n请相关人员及时跟进处理！"
    
    notify_dingtalk "低满意度告警" "$message"
}

# 处理超时告警
check_timeout_alerts() {
    log "检查处理超时告警..."
    
    TIMEOUT=$(curl -s "${API_BASE}/api/feedback/timeout?limit=20")
    COUNT=$(echo "$TIMEOUT" | jq -r '.count // 0')
    
    if [ "$COUNT" -eq 0 ]; then
        return
    fi
    
    log "发现 $COUNT 条超时反馈")
    
    message="⏰ **反馈处理超时告警**

以下反馈已超过SLA处理时间：

"
    
    echo "$TIMEOUT" | jq -r '.data[]' | while read -r item; do
        feedback_id=$(echo "$item" | jq -r '.id')
        priority=$(echo "$item" | jq -r '.priority')
        elapsed=$(echo "$item" | jq -r '.elapsed_minutes')
        handler=$(echo "$item" | jq -r '.handler_name // "未分配"')
        
        message="${message}• #$feedback_id [$priority] 已过${elapsed}分钟 处理人:$handler\n"
    done
    
    notify_dingtalk "反馈超时告警" "$message"
}

# 发送周报
send_weekly_report() {
    local week_end=$(date -d "last sunday" '+%Y-%m-%d')
    local week_start=$(date -d "$week_end -6 days" '+%Y-%m-%d')
    log "发送周报: $week_start ~ $week_end"
    
    STATS=$(curl -s "${API_BASE}/api/feedback/stats/weekly?start=${week_start}&end=${week_end}")
    
    total=$(echo "$STATS" | jq -r '.total // 0')
    resolved=$(echo "$STATS" | jq -r '.resolved // 0')
    rate=$(echo "$STATS" | jq -r '.resolution_rate // 0')
    satisfaction=$(echo "$STATS" | jq -r '.avg_satisfaction // 0')
    
    # 按分类统计
    by_category=$(echo "$STATS" | jq -r '.by_category')
    
    message="📊 **用户反馈周报** ($week_start ~ $week_end)

**整体数据**
- 反馈总数：$total
- 已解决：$resolved
- 解决率：$(echo "scale=1; $rate * 100" | bc 2>/dev/null || echo "N/A")%

**满意度**
- 平均评分：${satisfaction}/5.0

**问题分类**
"
    
    for cat in bug complaint consult feature suggestion; do
        count=$(echo "$by_category" | jq -r ".$cat // 0")
        if [ "$count" -gt 0 ]; then
            message="${message}- $cat: $count\n"
        fi
    done
    
    message="${message}\n---
*由自动化系统发送*"
    
    notify_dingtalk "用户反馈周报" "$message"
}

main() {
    init
    check_lock
    
    log "========== 开始通知处理 =========="
    
    # 状态变更通知
    notify_status_change
    
    # 满意度回访提醒
    send_satisfaction_reminder
    
    # 低满意度告警
    check_low_satisfaction
    
    # 处理超时告警
    check_timeout_alerts
    
    # 每日汇总（仅在早上9点执行）
    if [ "$(date '+%H')" = "09" ]; then
        send_daily_summary
    fi
    
    # 周报（仅在周一早上10点执行）
    if [ "$(date '+%u')" = "1" ] && [ "$(date '+%H')" = "10" ]; then
        send_weekly_report
    fi
    
    log "========== 通知处理完成 =========="
    
    release_lock
}

trap 'release_lock; exit 0' SIGTERM SIGINT

main "$@"
