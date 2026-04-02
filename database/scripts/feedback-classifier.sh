#!/bin/bash
# =============================================
# 反馈分类脚本 - feedback-classifier.sh
# 项目：智慧旅游综合服务平台
# 功能：对反馈内容进行自动分类和优先级评估
# =============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_BASE="http://192.168.1.5:3000"
LOG_DIR="/data/feedback/logs"
QUEUE_DIR="/data/feedback/queue"
PROCESSED_DIR="/data/feedback/processed"
LOCK_FILE="/data/feedback/locks/classifier.lock"

# 分类关键词配置（可分离到配置文件）
P0_KEYWORDS="无法下单|无法支付|崩溃|闪退|数据丢失|白屏|死机"
P1_KEYWORDS="很慢|卡顿|经常报错|体验差|一直转圈|加载不出来"
P2_KEYWORDS="有点慢|偶尔卡|小问题|不太流畅|出错|不好用"
P3_KEYWORDS="如果|可以更好|期待|希望改进|建议优化"

BUG_KEYWORDS="不能用|报错|打不开|无法|崩溃|卡顿|错误|bug"
COMPLAINT_KEYWORDS="差评|投诉|不满|太差|失望|垃圾|骗人|坑|态度差"
CONSULT_KEYWORDS="怎么|如何|请问|在哪里|怎么用|如何使用"
FEATURE_KEYWORDS="希望|能不能|建议增加|想要|增加一个|新增功能"
SUGGESTION_KEYWORDS="如果|可以更好|期待|改进|优化|建议"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [CLASSIFIER] $1" | tee -a "$LOG_DIR/classifier.log"
}

init() {
    mkdir -p "$LOG_DIR" "$PROCESSED_DIR" "/data/feedback/locks"
    log "分类脚本初始化"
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

# 关键词匹配计数
count_matches() {
    local content="$1"
    local keywords="$2"
    echo "$content" | grep -oiE "$keywords" | wc -l
}

# 分类函数
classify() {
    local content="$1"
    local category_score=0
    local priority_score=0
    local category="suggestion"
    local priority="P3"
    
    # 统计各类关键词命中次数
    local bug_count=$(count_matches "$content" "$BUG_KEYWORDS")
    local complaint_count=$(count_matches "$content" "$COMPLAINT_KEYWORDS")
    local consult_count=$(count_matches "$content" "$CONSULT_KEYWORDS")
    local feature_count=$(count_matches "$content" "$FEATURE_KEYWORDS")
    local suggestion_count=$(count_matches "$content" "$SUGGESTION_KEYWORDS")
    
    # 统计优先级关键词
    local p0_count=$(count_matches "$content" "$P0_KEYWORDS")
    local p1_count=$(count_matches "$content" "$P1_KEYWORDS")
    local p2_count=$(count_matches "$content" "$P2_KEYWORDS")
    
    # 计算优先级
    if [ "$p0_count" -gt 0 ] || [ "$bug_count" -gt 0 ]; then
        if [ "$p0_count" -gt 0 ]; then
            priority="P0"
            priority_score=10
        elif [ "$p1_count" -gt 0 ]; then
            priority="P1"
            priority_score=5
        elif [ "$p2_count" -gt 0 ]; then
            priority="P2"
            priority_score=2
        fi
    fi
    
    # 计算分类（按得分）
    declare -A scores
    scores[bug]=$bug_count
    scores[complaint]=$complaint_count
    scores[consult]=$consult_count
    scores[feature]=$feature_count
    scores[suggestion]=$suggestion_count
    
    # 投诉类提升优先级
    if [ "$complaint_count" -gt 0 ] && [ "$priority_score" -lt 5 ]; then
        priority="P1"
        priority_score=5
    fi
    
    # 找出最高分类
    local max_score=0
    for cat in bug complaint consult feature suggestion; do
        if [ "${scores[$cat]}" -gt "$max_score" ]; then
            max_score=${scores[$cat]}
            category=$cat
        fi
    done
    
    # 计算置信度
    local total=$((bug_count + complaint_count + consult_count + feature_count + suggestion_count))
    local confidence=0
    if [ "$total" -gt 0 ]; then
        confidence=$(echo "scale=4; $max_score / $total" | bc 2>/dev/null || echo "0.5")
    fi
    
    # 输出JSON
    cat <<EOF
{
  "category": "$category",
  "priority": "$priority",
  "confidence": $confidence,
  "scores": {
    "bug": $bug_count,
    "complaint": $complaint_count,
    "consult": $consult_count,
    "feature": $feature_count,
    "suggestion": $suggestion_count
  }
}
EOF
}

# 处理队列中的文件
process_queue() {
    local queue_files=$(find "$QUEUE_DIR" -type f -name '*.json' 2>/dev/null)
    
    if [ -z "$queue_files" ]; then
        log "队列为空，无需处理"
        return
    fi
    
    for queue_file in $queue_files; do
        log "处理队列文件: $queue_file"
        
        # 备份原文件
        mv "$queue_file" "$PROCESSED_DIR/$(basename $queue_file)"
        
        # 读取并处理每条反馈
        local processed_file="$PROCESSED_DIR/classified_$(basename $queue_file)"
        
        while IFS= read -r line; do
            # 跳过空行
            [ -z "$line" ] && continue
            
            # 提取content字段
            content=$(echo "$line" | jq -r '.content // empty')
            feedback_id=$(echo "$line" | jq -r '.id // "unknown"')
            
            if [ -z "$content" ] || [ "$content" = "null" ]; then
                continue
            fi
            
            # 执行分类
            result=$(classify "$content")
            
            # 合并结果
            classified=$(echo "$line" | jq --argjson class "$result" '. + {classified: $class}')
            
            # 发送到API更新
            echo "$classified" | jq -r '.classified.category' > /dev/null
            if [ $? -eq 0 ]; then
                category=$(echo "$result" | jq -r '.category')
                priority=$(echo "$result" | jq -r '.priority')
                confidence=$(echo "$result" | jq -r '.confidence')
                
                # 调用API更新分类
                curl -s -X PUT "${API_BASE}/api/feedback/${feedback_id}/classify" \
                    -H "Content-Type: application/json" \
                    -d "{\"category\":\"$category\",\"priority\":\"$priority\",\"confidence\":$confidence}" > /dev/null 2>&1
                
                log "反馈 $feedback_id -> 分类:$category, 优先级:$priority, 置信度:$confidence"
            fi
            
            # 追加到处理结果
            echo "$classified" >> "$processed_file"
            
        done < "$PROCESSED_DIR/$(basename $queue_file)"
        
        # 删除处理过的原文件
        rm -f "$PROCESSED_DIR/$(basename $queue_file)"
    done
}

# 分类统计
report_stats() {
    log "=== 分类统计 ==="
    
    local classified_files=$(find "$PROCESSED_DIR" -type f -name 'classified_*.json' 2>/dev/null)
    if [ -n "$classified_files" ]; then
        log "今日已处理: $(cat $classified_files 2>/dev/null | wc -l) 条"
    fi
}

main() {
    init
    check_lock
    
    log "========== 开始反馈分类 =========="
    
    process_queue
    report_stats
    
    log "========== 分类完成 =========="
    
    release_lock
}

trap 'release_lock; exit 0' SIGTERM SIGINT

main "$@"
