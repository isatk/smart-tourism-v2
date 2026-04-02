#!/bin/bash
# =============================================
# 反馈收集脚本 - feedback-collector.sh
# 项目：智慧旅游综合服务平台
# 功能：从各渠道收集用户反馈
# =============================================

set -e

# 配置
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_BASE="http://192.168.1.5:3000"
LOG_DIR="/data/feedback/logs"
LOCK_FILE="/data/feedback/locks/collector.lock"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [COLLECTOR] $1" | tee -a "$LOG_DIR/collector.log"
}

# 初始化
init() {
    mkdir -p "$LOG_DIR" "/data/feedback/locks" "/data/feedback/queue"
    log "反馈收集脚本初始化"
}

# 检查锁
check_lock() {
    if [ -f "$LOCK_FILE" ]; then
        LOCK_PID=$(cat "$LOCK_FILE")
        if kill -0 "$LOCK_PID" 2>/dev/null; then
            log "上一个进程仍在运行 (PID: $LOCK_PID)，退出"
            exit 0
        else
            log "发现过期锁文件，清理中"
            rm -f "$LOCK_FILE"
        fi
    fi
    echo $$ > "$LOCK_FILE"
}

# 释放锁
release_lock() {
    rm -f "$LOCK_FILE"
}

# 收集小程序客服消息
collect_miniprogram() {
    log "开始收集小程序客服消息..."
    
    # 调用API获取待处理的客服消息
    RESPONSE=$(curl -s -X POST "${API_BASE}/api/feedback/miniprogram/fetch" \
        -H "Content-Type: application/json" \
        -d '{"status": "new", "limit": 100}')
    
    if [ $? -eq 0 ]; then
        COUNT=$(echo "$RESPONSE" | jq -r '.count // 0')
        log "获取到 $COUNT 条新消息"
        
        # 将消息写入队列文件
        if [ "$COUNT" -gt 0 ]; then
            QUEUE_FILE="/data/feedback/queue/miniprogram_$(date '+%Y%m%d_%H%M%S').json"
            echo "$RESPONSE" | jq -r '.data[]' > "$QUEUE_FILE" 2>/dev/null || echo "$RESPONSE" > "$QUEUE_FILE"
            log "消息已写入队列: $QUEUE_FILE"
        fi
    else
        log "获取小程序消息失败"
    fi
}

# 收集评价数据
collect_rating() {
    log "开始收集评价数据..."
    
    # 获取低分评价（3分及以下）
    RESPONSE=$(curl -s -X GET "${API_BASE}/api/feedback/rating/fetch?minScore=1&maxScore=3&limit=50")
    
    if [ $? -eq 0 ]; then
        COUNT=$(echo "$RESPONSE" | jq -r '.count // 0')
        log "获取到 $COUNT 条低分评价")
        
        if [ "$COUNT" -gt 0 ]; then
            QUEUE_FILE="/data/feedback/queue/rating_$(date '+%Y%m%d_%H%M%S').json"
            echo "$RESPONSE" | jq -r '.data[]' > "$QUEUE_FILE" 2>/dev/null || echo "$RESPONSE" > "$QUEUE_FILE"
            log "评价已写入队列: $QUEUE_FILE"
        fi
    fi
}

# 收集问卷提交
collect_survey() {
    log "开始收集问卷提交..."
    
    RESPONSE=$(curl -s -X GET "${API_BASE}/api/feedback/survey/fetch?status=submitted&limit=100")
    
    if [ $? -eq 0 ]; then
        COUNT=$(echo "$RESPONSE" | jq -r '.count // 0')
        log "获取到 $COUNT 份新问卷")
        
        if [ "$COUNT" -gt 0 ]; then
            QUEUE_FILE="/data/feedback/queue/survey_$(date '+%Y%m%d_%H%M%S').json"
            echo "$RESPONSE" | jq -r '.data[]' > "$QUEUE_FILE" 2>/dev/null || echo "$RESPONSE" > "$QUEUE_FILE"
            log "问卷已写入队列: $QUEUE_FILE"
        fi
    fi
}

# 标记已收集的消息（防止重复）
mark_collected() {
    local channel="$1"
    local ids="$2"
    
    curl -s -X POST "${API_BASE}/api/feedback/${channel}/mark" \
        -H "Content-Type: application/json" \
        -d "{\"ids\": $ids}" > /dev/null
}

# 统计汇报
report_stats() {
    log "=== 收集统计 ==="
    log "队列文件数: $(ls -1 /data/feedback/queue/ 2>/dev/null | wc -l)"
    log "待处理反馈: $(find /data/feedback/queue/ -type f -name '*.json' -exec cat {} \; 2>/dev/null | jq -s 'length' || echo 0)"
}

# 主函数
main() {
    init
    check_lock
    
    log "========== 开始反馈收集 =========="
    
    # 按优先级收集各渠道
    collect_miniprogram
    collect_rating
    collect_survey
    
    report_stats
    
    log "========== 收集完成 =========="
    
    release_lock
}

# 信号处理
trap 'release_lock; log "收到终止信号，退出"; exit 0' SIGTERM SIGINT

# 运行
main "$@"
