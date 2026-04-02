#!/bin/bash
# ============================================================
# XtraBackup物理备份脚本
# 功能: 使用Percona XtraBackup进行物理备份
# 执行时间: 每天凌晨4:00
# 特点: 热备份，不锁表，恢复速度快
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
BACKUP_DIR="${BACKUP_ROOT}/full/xtrabackup"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL配置
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
MYSQL_DATADIR="/var/lib/mysql"

# 备份配置
RETENTION_DAYS=7
TIME_FORMAT=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="xtrabackup_${TIME_FORMAT}"
BACKUP_TARGET="${BACKUP_DIR}/${BACKUP_NAME}"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_FILE="${LOG_DIR}/xtrabackup_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    /data/backup/scripts/backup_alert.sh "XtraBackup备份失败: $1" P1
    exit 1
}

check_xtrabackup() {
    log "检查XtraBackup安装..."
    if command -v xtrabackup &> /dev/null; then
        XTRABACKUP_VERSION=$(xtrabackup --version)
        log "XtraBackup已安装: $XTRABACKUP_VERSION"
    else
        error_exit "XtraBackup未安装，请先安装: yum install percona-xtrabackup"
    fi
}

create_backup_dir() {
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR"
    fi
    if [ ! -d "$LOG_DIR" ]; then
        mkdir -p "$LOG_DIR"
    fi
}

backup_database() {
    log "开始XtraBackup物理备份..."
    log "备份目录: $BACKUP_TARGET"
    
    # 执行XtraBackup备份
    xtrabackup --backup \
        --user="$MYSQL_USER" \
        --password="$MYSQL_PASS" \
        --target-dir="$BACKUP_TARGET" \
        --datadir="$MYSQL_DATADIR" \
        2>> "$LOG_FILE"
    
    if [ $? -ne 0 ]; then
        error_exit "XtraBackup备份失败"
    fi
    
    log "备份文件复制完成"
}

prepare_backup() {
    log "准备备份(apply-log)..."
    
    xtrabackup --prepare \
        --target-dir="$BACKUP_TARGET" \
        2>> "$LOG_FILE"
    
    if [ $? -ne 0 ]; then
        error_exit "XtraBackup prepare失败"
    fi
    
    log "备份准备完成"
}

verify_backup() {
    log "验证备份..."
    
    if [ -d "$BACKUP_TARGET" ]; then
        FILE_COUNT=$(find "$BACKUP_TARGET" -type f | wc -l)
        log "备份文件数量: $FILE_COUNT"
        
        # 检查关键文件
        if [ -f "${BACKUP_TARGET}/xtrabackup_checkpoints" ]; then
            log "备份检查点文件存在"
            cat "${BACKUP_TARGET}/xtrabackup_checkpoints" >> "$LOG_FILE"
        else
            error_exit "备份检查点文件缺失"
        fi
    else
        error_exit "备份目录不存在"
    fi
}

rotation_backup() {
    log "清理过期备份(保留${RETENTION_DAYS}天)..."
    find "$BACKUP_DIR" -type d -name "xtrabackup_*" -mtime +${RETENTION_DAYS} -exec rm -rf {} \;
    
    BACKUP_COUNT=$(find "$BACKUP_DIR" -type d -name "xtrabackup_*" | wc -l)
    log "当前保留备份数量: $BACKUP_COUNT"
}

# ==================== 主程序 ====================

main() {
    log "========== 开始XtraBackup物理备份 =========="
    log "备份类型: XtraBackup物理备份"
    
    START_TIME=$(date +%s)
    
    check_xtrabackup
    create_backup_dir
    backup_database
    prepare_backup
    verify_backup
    rotation_backup
    
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    log "备份耗时: ${DURATION}秒"
    
    # 计算备份大小
    BACKUP_SIZE=$(du -sh "$BACKUP_TARGET" 2>/dev/null | cut -f1)
    log "备份大小: $BACKUP_SIZE"
    
    log "========== XtraBackup物理备份完成 =========="
}

main

exit 0
