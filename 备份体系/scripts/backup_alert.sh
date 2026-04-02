#!/bin/bash
# ============================================================
# 备份失败告警脚本
# 功能: 发送备份告警通知
# ============================================================

# ==================== 告警配置 ====================

# Telegram配置
TELEGRAM_BOT_TOKEN=""
TELEGRAM_CHAT_ID="1208883181"

# 邮件配置
EMAIL_TO="lotus@example.com"
EMAIL_FROM="backup@weiqing.local"
SMTP_SERVER="smtp.example.com"
SMTP_PORT="587"
SMTP_USER="backup@example.com"
SMTP_PASS=""

# 告警开关
ENABLE_EMAIL=false
ENABLE_TELEGRAM=false
ENABLE_SMS=false

# 服务器信息
SERVER_IP="192.168.1.5"
SERVER_NAME="智慧旅游服务器"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

get_alert_emoji() {
    local level="$1"
    case "$level" in
        P0) echo "🚨" ;;
        P1) echo "🔴" ;;
        P2) echo "⚠️" ;;
        P3) echo "ℹ️" ;;
        *) echo "📢" ;;
    esac
}

get_alert_color() {
    local level="$1"
    case "$level" in
        P0) echo "red" ;;
        P1) echo "red" ;;
        P2) echo "yellow" ;;
        P3) echo "green" ;;
        *) echo "blue" ;;
    esac
}

format_message() {
    local message="$1"
    local level="$2"
    local emoji=$(get_alert_emoji "$level")
    
    echo "${emoji} 【${level}告警】${message}"
}

send_telegram() {
    local msg="$1"
    local level="$2"
    
    if [ "$ENABLE_TELEGRAM" != "true" ] || [ -z "$TELEGRAM_BOT_TOKEN" ]; then
        log "Telegram未配置或未启用"
        return 1
    fi
    
    local emoji=$(get_alert_emoji "$level")
    local message="${emoji} ${msg}
    
📋 详情:
服务器: ${SERVER_NAME} (${SERVER_IP})
时间: $(date '+%Y-%m-%d %H:%M:%S')
级别: ${level}"

    local telegram_url="https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage"
    
    response=$(curl -s -X POST "$telegram_url" \
        -d "chat_id=${TELEGRAM_CHAT_ID}" \
        -d "text=${message}" \
        -d "parse_mode=HTML")
    
    if echo "$response" | grep -q '"ok":true'; then
        log "Telegram告警发送成功"
        return 0
    else
        log "Telegram告警发送失败: $response"
        return 1
    fi
}

send_email() {
    local subject="$1"
    local body="$2"
    local level="$3"
    
    if [ "$ENABLE_EMAIL" != "true" ]; then
        log "邮件告警未启用"
        return 1
    fi
    
    local email_subject="[${level}] ${SERVER_NAME} - ${subject}"
    
    local email_body="
备份告警通知
==============

服务器: ${SERVER_NAME}
IP: ${SERVER_IP}
级别: ${level}
时间: $(date '+%Y-%m-%d %H:%M:%S')

详情:
${body}

---
此邮件由备份监控系统自动发送
"
    
    # 使用sendmail或mail命令发送
    if command -v mail &> /dev/null; then
        echo "$email_body" | mail -s "$email_subject" -r "$EMAIL_FROM" "$EMAIL_TO"
        log "邮件告警发送成功"
    elif command -v sendmail &> /dev/null; then
        sendmail -f "$EMAIL_FROM" -t "$EMAIL_TO" <<-EOSIGNAL
		Subject: $email_subject
		From: $EMAIL_FROM
		To: $EMAIL_TO
		
		$email_body
	EOSIGNAL
        log "邮件告警发送成功"
    else
        log "邮件命令不可用"
        return 1
    fi
}

send_sms() {
    local message="$1"
    
    if [ "$ENABLE_SMS" != "true" ]; then
        log "短信告警未启用"
        return 1
    fi
    
    # 需要配置短信网关
    log "短信告警需要配置短信网关"
}

send_alert() {
    local message="$1"
    local level="${2:-P3}"
    
    log "发送告警: $message (级别: $level)"
    
    # 根据级别决定发送方式
    case "$level" in
        P0)
            # 紧急: 所有渠道
            send_telegram "$message" "$level"
            send_email "紧急告警" "$message" "$level"
            send_sms "$message"
            ;;
        P1)
            # 严重: Telegram + 邮件
            send_telegram "$message" "$level"
            send_email "严重告警" "$message" "$level"
            ;;
        P2)
            # 警告: Telegram
            send_telegram "$message" "$level"
            ;;
        P3)
            # 提示: 仅记录
            log "提示: $message"
            ;;
    esac
}

test_alert() {
    log "========== 测试告警 =========="
    
    echo ""
    echo "正在测试各告警渠道..."
    echo ""
    
    echo "1. 测试日志记录:"
    log "这是一条测试日志"
    echo ""
    
    echo "2. 测试Telegram:"
    if [ "$ENABLE_TELEGRAM" == "true" ] && [ -n "$TELEGRAM_BOT_TOKEN" ]; then
        send_telegram "这是一条测试消息" "P3"
    else
        echo "Telegram未配置，跳过"
    fi
    echo ""
    
    echo "3. 测试邮件:"
    if [ "$ENABLE_EMAIL" == "true" ]; then
        send_email "测试邮件" "这是一封测试邮件" "P3"
    else
        echo "邮件未启用，跳过"
    fi
    echo ""
    
    echo "测试完成!"
    echo ""
    echo "配置说明:"
    echo "  1. 编辑此脚本配置 Telegram Bot Token"
    echo "  2. 设置 ENABLE_TELEGRAM=true"
    echo "  3. 重新运行测试"
}

show_status() {
    echo "========== 告警配置状态 =========="
    echo "邮件告警: $([ "$ENABLE_EMAIL" == "true" ] && echo "✅ 启用" || echo "❌ 禁用")"
    echo "Telegram: $([ "$ENABLE_TELEGRAM" == "true" ] && echo "✅ 启用" || echo "❌ 禁用")"
    echo "短信: $([ "$ENABLE_SMS" == "true" ] && echo "✅ 启用" || echo "❌ 禁用")"
    echo ""
    echo "服务器: $SERVER_NAME ($SERVER_IP)"
    echo "接收邮箱: $EMAIL_TO"
    echo "Telegram Chat ID: $TELEGRAM_CHAT_ID"
    echo "=================================="
}

usage() {
    echo "用法: $0 <消息> [级别] [test|status]"
    echo ""
    echo "示例:"
    echo "  $0 \"备份失败\" P1              # 发送P1级别告警"
    echo "  $0 \"测试\" P3                   # 发送P3级别消息"
    echo "  $0 test                        # 测试告警配置"
    echo "  $0 status                      # 查看告警配置状态"
    echo ""
    echo "告警级别:"
    echo "  P0 - 紧急 (存储空间不足等)"
    echo "  P1 - 严重 (备份失败等)"
    echo "  P2 - 警告 (备份大小异常等)"
    echo "  P3 - 提示 (一般信息)"
    exit 1
}

# ==================== 主程序 ====================

case "$1" in
    test)
        test_alert
        exit 0
        ;;
    status)
        show_status
        exit 0
        ;;
    "")
        usage
        ;;
esac

MESSAGE="$1"
LEVEL="${2:-P3}"

# 验证级别
case "$LEVEL" in
    P0|P1|P2|P3) ;;
    *)
        echo "无效的告警级别: $LEVEL"
        echo "有效级别: P0, P1, P2, P3"
        exit 1
        ;;
esac

send_alert "$MESSAGE" "$LEVEL"

exit 0
