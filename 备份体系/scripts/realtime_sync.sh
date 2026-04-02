#!/bin/bash
# ============================================================
# 实时同步脚本
# 功能: 使用rsync将本地备份实时同步到异地存储
# 执行方式: 后台持续运行 (nohup)
# ============================================================

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
REMOTE_HOST="192.168.1.100"
REMOTE_USER="backup"
REMOTE_DIR="/data/backup/remote"
REMOTE_SSH_KEY="/root/.ssh/backup_key"

# 同步源目录
SYNC_SOURCES=(
    "/data/backup/full/daily"
    "/data/backup/full/weekly"
    "/data/backup/binlog"
)

# rsync配置
RSYNC_OPTS="-avz --delete --progress"
BANDWIDTH_LIMIT=""  # 例如: --bwlimit=1000 (KB/s)

# 日志
LOG_DIR="${BACKUP_ROOT}/logs"
SYNC_LOG="${LOG_DIR}/realtime_sync_$(date +%Y%m%d).log"
PID_FILE="${BACKUP_ROOT}/scripts/realtime_sync.pid"

# 同步间隔(秒)
SYNC_INTERVAL=3600  # 1小时

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$SYNC_LOG"
}

error_exit() {
    log "【错误】$1"
    /data/backup/scripts/backup_alert.sh "异地同步失败: $1" P1
    exit 1
}

check_remote() {
    log "检查远程连接..."
    if ssh -i "$REMOTE_SSH_KEY" -o ConnectTimeout=10 "$REMOTE_USER@$REMOTE_HOST" "echo ok" > /dev/null 2>&1; then
        log "远程连接正常"
        return 0
    else
        log "远程连接失败"
        return 1
    fi
}

sync_directory() {
    local source_dir="$1"
    local dest_dir="${REMOTE_DIR}/$(basename "$source_dir")"
    
    log "同步目录: $source_dir -> ${REMOTE_HOST}:$dest_dir"
    
    rsync $RSYNC_OPTS $BANDWIDTH_LIMIT \
        -e "ssh -i $REMOTE_SSH_KEY -o StrictHostKeyChecking=no" \
        "$source_dir/" \
        "$REMOTE_USER@$REMOTE_HOST:$dest_dir/" >> "$SYNC_LOG" 2>&1
    
    if [ $? -eq 0 ]; then
        log "同步完成: $source_dir"
        return 0
    else
        log "同步失败: $source_dir"
        return 1
    fi
}

sync_all() {
    log "========== 开始异地同步 =========="
    
    # 检查远程连接
    if ! check_remote; then
        log "远程服务器不可用，跳过本次同步"
        return 1
    fi
    
    FAILED=0
    for source in "${SYNC_SOURCES[@]}"; do
        if [ -d "$source" ]; then
            if ! sync_directory "$source"; then
                ((FAILED++))
            fi
        else
            log "目录不存在，跳过: $source"
        fi
    done
    
    if [ $FAILED -eq 0 ]; then
        log "所有同步任务完成"
        return 0
    else
        log "有 $FAILED 个同步任务失败"
        return 1
    fi
}

get_status() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "运行中 (PID: $PID)"
            return 0
        fi
    fi
    echo "未运行"
    return 1
}

stop_sync() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            log "停止同步进程 (PID: $PID)"
            kill "$PID"
            rm -f "$PID_FILE"
        else
            rm -f "$PID_FILE"
        fi
    fi
}

# ==================== 主程序 ====================

case "$1" in
    start)
        # 检查是否已运行
        if get_status; then
            echo "实时同步已在运行"
            exit 1
        fi
        
        log "启动实时同步..."
        echo $$ > "$PID_FILE"
        
        while true; do
            sync_all
            log "等待${SYNC_INTERVAL}秒后进行下次同步..."
            sleep "$SYNC_INTERVAL"
        fi
        ;;
    stop)
        stop_sync
        log "实时同步已停止"
        ;;
    status)
        get_status
        ;;
    sync)
        sync_all
        ;;
    *)
        echo "用法: $0 {start|stop|status|sync}"
        echo "  start  - 启动实时同步(后台运行)"
        echo "  stop   - 停止实时同步"
        echo "  status - 查看同步状态"
        echo "  sync   - 执行一次同步"
        exit 1
        ;;
esac

exit 0
