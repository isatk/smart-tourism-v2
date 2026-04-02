#!/bin/bash
# ============================================================
# 备份任务监控脚本
# 功能: 监控备份任务是否正常运行
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
LOG_DIR="${BACKUP_ROOT}/logs"
SCRIPTS_DIR="${BACKUP_ROOT}/scripts"

# 监控配置
MAX_BACKUP_RUNTIME=7200  # 最大备份运行时长(秒) = 2小时
MONITOR_INTERVAL=300    # 监控间隔(秒) = 5分钟

# 进程名称
BACKUP_PROCESSES="mysqldump|xtrabackup|mysqlbinlog"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_FILE="${LOG_DIR}/monitor_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

usage() {
    echo "用法: $0 [verbose|continuous]"
    echo ""
    echo "示例:"
    echo "  $0            # 单次检查"
    echo "  $0 verbose    # 详细模式"
    echo "  $0 continuous # 持续监控"
    exit 1
}

check_backup_processes() {
    log "检查备份进程..."
    
    local running_procs=$(ps aux | grep -E "$BACKUP_PROCESSES" | grep -v grep | wc -l)
    
    if [ "$running_procs" -gt 0 ]; then
        log "发现 $running_procs 个备份进程正在运行"
        
        if [ "$VERBOSE" == "yes" ]; then
            ps aux | grep -E "$BACKUP_PROCESSES" | grep -v grep | while read line; do
                log "  $line"
            done
        fi
        
        return 1
    else
        log "无备份进程运行"
        return 0
    fi
}

check_backup_logs() {
    log "检查备份日志..."
    
    # 检查最近的备份日志
    local recent_logs=$(find "$LOG_DIR" -name "*.log" -mmin -60 2>/dev/null)
    
    if [ -n "$recent_logs" ]; then
        for log in $recent_logs; do
            local basename=$(basename "$log")
            
            # 检查是否有错误
            local errors=$(grep -c "错误\|失败\|error\|fail\|ERROR" "$log" 2>/dev/null || echo "0")
            
            if [ "$errors" -gt 0 ]; then
                log "⚠️ $basename 包含 $errors 个错误记录"
                
                if [ "$VERBOSE" == "yes" ]; then
                    grep -E "错误|失败|error|fail|ERROR" "$log" | tail -5 | while read line; do
                        log "  $line"
                    done
                fi
                
                return 1
            fi
        done
        
        log "最近日志检查通过"
        return 0
    else
        log "警告: 最近60分钟无备份日志"
        return 2
    fi
}

check_last_backup() {
    log "检查最后备份状态..."
    
    # 检查每日全量备份
    local last_daily=$(ls -t "${BACKUP_ROOT}/full/daily"/*.sql.gz 2>/dev/null | head -1)
    
    if [ -n "$last_daily" ]; then
        local last_time=$(stat -c%Y "$last_daily" 2>/dev/null || stat -f%Y "$last_daily")
        local current_time=$(date +%s)
        local age=$((current_time - last_time))
        
        log "最后每日备份: $(basename "$last_daily")"
        log "备份时间: $(date -d @$last_time '+%Y-%m-%d %H:%M:%S')"
        log "距现在: $((age / 3600)) 小时 $(( (age % 3600) / 60 )) 分钟"
        
        # 检查是否超过26小时未备份
        if [ $age -gt $((26 * 3600)) ]; then
            log "⚠️ 警告: 超过26小时未执行每日全量备份"
            return 1
        fi
        
        return 0
    else
        log "❌ 未找到每日全量备份"
        return 1
    fi
}

check_backup_runtime() {
    log "检查备份运行时长..."
    
    # 检查是否有长时间运行的备份进程
    ps aux | grep -E "$BACKUP_PROCESSES" | grep -v grep | while read line; do
        local pid=$(echo "$line" | awk '{print $2}')
        local start_time=$(ps -o lstart= -p "$pid" 2>/dev/null)
        
        if [ -n "$pid" ]; then
            # 计算进程运行时长
            local etime=$(ps -o etime= -p "$pid" 2>/dev/null | tr -d ' ')
            
            log "进程 PID:$pid 运行时间: $etime"
            
            # 注意: 这里简化判断，实际需要解析etime格式
        fi
    done
}

check_storage_space() {
    log "检查存储空间..."
    
    local usage=$(df "$BACKUP_ROOT" | awk 'NR==2 {print $5}' | sed 's/%//')
    
    if [ "$usage" -gt 90 ]; then
        log "🚨 严重: 存储空间使用率 ${usage}%，超过90%"
        /data/backup/scripts/backup_alert.sh "存储空间严重不足，使用率${usage}%" P0
        return 1
    elif [ "$usage" -gt 80 ]; then
        log "⚠️ 警告: 存储空间使用率 ${usage}%，超过80%"
        /data/backup/scripts/backup_alert.sh "存储空间不足，使用率${usage}%" P2
        return 1
    else
        log "存储空间正常: 使用率 ${usage}%"
        return 0
    fi
}

send_summary() {
    local status="$1"
    
    if [ "$status" -eq 0 ]; then
        log "========== 监控结果: ✅ 正常 =========="
    else
        log "========== 监控结果: ⚠️ 需要关注 =========="
    fi
}

continuous_monitor() {
    log "开始持续监控模式..."
    log "按 Ctrl+C 停止"
    
    while true; do
        log "========== $(date '+%Y-%m-%d %H:%M:%S') 监控 =========="
        
        STATUS=0
        
        check_storage_space || STATUS=1
        check_backup_processes || STATUS=1
        check_backup_logs || STATUS=$((STATUS || $?))
        check_last_backup || STATUS=1
        
        send_summary $STATUS
        
        log "等待 ${MONITOR_INTERVAL} 秒..."
        sleep "$MONITOR_INTERVAL"
    done
}

# ==================== 主程序 ====================

VERBOSE="no"
MODE="single"

case "$1" in
    verbose)
        VERBOSE="yes"
        ;;
    continuous)
        MODE="continuous"
        ;;
    help)
        usage
        ;;
esac

log "========== 备份任务监控 =========="

if [ "$MODE" == "continuous" ]; then
    continuous_monitor
else
    STATUS=0
    
    check_storage_space || STATUS=1
    check_backup_processes || STATUS=1
    check_backup_logs || STATUS=$((STATUS || $?))
    check_last_backup || STATUS=1
    
    send_summary $STATUS
fi

exit $STATUS
