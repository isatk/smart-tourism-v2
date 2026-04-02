#!/bin/bash
# ============================================================
# 备份轮转脚本
# 功能: 自动清理过期备份文件
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"

# 保留策略(天)
DAILY_RETENTION=30
WEEKLY_RETENTION=90
XTRABACKUP_RETENTION=7
INCREMENTAL_RETENTION=7
BINLOG_RETENTION=7

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_DIR="${BACKUP_ROOT}/logs"
LOG_FILE="${LOG_DIR}/rotation_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    exit 1
}

usage() {
    echo "用法: $0 [help]"
    echo ""
    echo "备份轮转会根据保留策略自动清理过期备份文件"
    exit 1
}

rotate_daily() {
    log "清理每日全量备份(保留${DAILY_RETENTION}天)..."
    
    local count_before=$(find "${BACKUP_ROOT}/full/daily" -name "*.sql.gz" 2>/dev/null | wc -l)
    
    find "${BACKUP_ROOT}/full/daily" -name "*.sql.gz" -mtime +${DAILY_RETENTION} -delete 2>/dev/null || true
    
    local count_after=$(find "${BACKUP_ROOT}/full/daily" -name "*.sql.gz" 2>/dev/null | wc -l)
    local deleted=$((count_before - count_after))
    
    log "每日备份: 删除 $deleted 个过期文件，保留 $count_after 个"
}

rotate_weekly() {
    log "清理每周全量备份(保留${WEEKLY_RETENTION}天)..."
    
    local count_before=$(find "${BACKUP_ROOT}/full/weekly" -name "*.sql.gz" 2>/dev/null | wc -l)
    
    find "${BACKUP_ROOT}/full/weekly" -name "*.sql.gz" -mtime +${WEEKLY_RETENTION} -delete 2>/dev/null || true
    
    local count_after=$(find "${BACKUP_ROOT}/full/weekly" -name "*.sql.gz" 2>/dev/null | wc -l)
    local deleted=$((count_before - count_after))
    
    log "每周备份: 删除 $deleted 个过期文件，保留 $count_after 个"
}

rotate_xtrabackup() {
    log "清理XtraBackup备份(保留${XTRABACKUP_RETENTION}天)..."
    
    local count_before=$(find "${BACKUP_ROOT}/full/xtrabackup" -type d -name "xtrabackup_*" 2>/dev/null | wc -l)
    
    find "${BACKUP_ROOT}/full/xtrabackup" -type d -name "xtrabackup_*" -mtime +${XTRABACKUP_RETENTION} -exec rm -rf {} \; 2>/dev/null || true
    
    local count_after=$(find "${BACKUP_ROOT}/full/xtrabackup" -type d -name "xtrabackup_*" 2>/dev/null | wc -l)
    local deleted=$((count_before - count_after))
    
    log "XtraBackup: 删除 $deleted 个过期目录，保留 $count_after 个"
}

rotate_incremental() {
    log "清理增量备份(保留${INCREMENTAL_RETENTION}天)..."
    
    local count_before=$(find "${BACKUP_ROOT}/incremental" -name "*.sql.gz" 2>/dev/null | wc -l)
    
    find "${BACKUP_ROOT}/incremental" -name "*.sql.gz" -mtime +${INCREMENTAL_RETENTION} -delete 2>/dev/null || true
    
    local count_after=$(find "${BACKUP_ROOT}/incremental" -name "*.sql.gz" 2>/dev/null | wc -l)
    local deleted=$((count_before - count_after))
    
    log "增量备份: 删除 $deleted 个过期文件，保留 $count_after 个"
}

rotate_binlog() {
    log "清理binlog备份(保留${BINLOG_RETENTION}天)..."
    
    local count_before=$(find "${BACKUP_ROOT}/binlog" -name "mysql-bin.*" 2>/dev/null | wc -l)
    
    find "${BACKUP_ROOT}/binlog" -name "mysql-bin.*" -mtime +${BINLOG_RETENTION} -delete 2>/dev/null || true
    
    local count_after=$(find "${BACKUP_ROOT}/binlog" -name "mysql-bin.*" 2>/dev/null | wc -l)
    local deleted=$((count_before - count_after))
    
    log "Binlog: 删除 $deleted 个过期文件，保留 $count_after 个"
}

rotate_logs() {
    log "清理旧日志文件(保留30天)..."
    
    find "${LOG_DIR}" -name "*.log" -mtime +30 -delete 2>/dev/null || true
}

rotate_pre_restore() {
    log "清理预恢复备份(保留7天)..."
    
    find "${BACKUP_ROOT}/full/pre_restore" -name "*.sql.gz" -mtime +7 -delete 2>/dev/null || true
}

calculate_space() {
    log "========== 备份存储统计 =========="
    
    local total_size=$(du -sh "${BACKUP_ROOT}" 2>/dev/null | cut -f1)
    log "备份总大小: $total_size"
    
    local daily_size=$(du -sh "${BACKUP_ROOT}/full/daily" 2>/dev/null | cut -f1)
    log "每日备份: $daily_size"
    
    local weekly_size=$(du -sh "${BACKUP_ROOT}/full/weekly" 2>/dev/null | cut -f1)
    log "每周备份: $weekly_size"
    
    local xtrabackup_size=$(du -sh "${BACKUP_ROOT}/full/xtrabackup" 2>/dev/null | cut -f1)
    log "XtraBackup: $xtrabackup_size"
    
    local incremental_size=$(du -sh "${BACKUP_ROOT}/incremental" 2>/dev/null | cut -f1)
    log "增量备份: $incremental_size"
    
    local binlog_size=$(du -sh "${BACKUP_ROOT}/binlog" 2>/dev/null | cut -f1)
    log "Binlog: $binlog_size"
}

show_summary() {
    log "========== 轮转完成 =========="
    log "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
    calculate_space
    log "==========================="
}

# ==================== 主程序 ====================

if [ "$1" == "help" ]; then
    usage
fi

log "========== 开始备份轮转 =========="

START_TIME=$(date +%s)

# 确保目录存在
mkdir -p "${BACKUP_ROOT}/full/daily"
mkdir -p "${BACKUP_ROOT}/full/weekly"
mkdir -p "${BACKUP_ROOT}/full/xtrabackup"
mkdir -p "${BACKUP_ROOT}/full/pre_restore"
mkdir -p "${BACKUP_ROOT}/incremental"
mkdir -p "${BACKUP_ROOT}/binlog"
mkdir -p "${LOG_DIR}"

# 执行轮转
rotate_daily
rotate_weekly
rotate_xtrabackup
rotate_incremental
rotate_binlog
rotate_logs
rotate_pre_restore

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
log "轮转耗时: ${DURATION}秒"

show_summary

log "========== 备份轮转完成 =========="

exit 0
