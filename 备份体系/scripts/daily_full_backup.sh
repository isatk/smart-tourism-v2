#!/bin/bash
# ============================================================
# 每日全量备份脚本
# 功能: 使用mysqldump对weiqing数据库进行完整逻辑备份
# 执行时间: 每天凌晨2:00
# ============================================================

set -e  # 遇到错误立即退出

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
BACKUP_DIR="${BACKUP_ROOT}/full/daily"
LOG_DIR="${BACKUP_ROOT}/logs"
SCRIPTS_DIR="${BACKUP_ROOT}/scripts"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
DB_NAME="weiqing"

# 备份配置
RETENTION_DAYS=30
DATE_FORMAT=$(date +%Y%m%d)
TIME_FORMAT=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_daily_${TIME_FORMAT}.sql.gz"

# 日志文件
LOG_FILE="${LOG_DIR}/daily_full_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    /data/backup/scripts/backup_alert.sh "每日全量备份失败: $1" P1
    exit 1
}

check_mysql() {
    log "检查MySQL连接..."
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "SELECT 1;" > /dev/null 2>&1; then
        log "MySQL连接正常"
        return 0
    else
        error_exit "MySQL连接失败"
    fi
}

create_backup_dir() {
    if [ ! -d "$BACKUP_DIR" ]; then
        log "创建备份目录: $BACKUP_DIR"
        mkdir -p "$BACKUP_DIR"
    fi
    if [ ! -d "$LOG_DIR" ]; then
        mkdir -p "$LOG_DIR"
    fi
}

backup_database() {
    log "开始备份数据库: $DB_NAME"
    log "备份文件: $BACKUP_FILE"
    
    # 执行mysqldump备份
    mysqldump -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        --single-transaction \
        --quick \
        --lock-tables=false \
        --routines \
        --triggers \
        --events \
        --hex-blob \
        --master-data=2 \
        "$DB_NAME" | gzip > "$BACKUP_FILE"
    
    if [ $? -eq 0 ] && [ -f "$BACKUP_FILE" ]; then
        log "备份完成"
    else
        error_exit "备份文件创建失败"
    fi
}

verify_backup() {
    log "验证备份文件..."
    
    # 检查文件大小
    FILE_SIZE=$(stat -c%s "$BACKUP_FILE" 2>/dev/null || stat -f%z "$BACKUP_FILE")
    if [ "$FILE_SIZE" -eq 0 ]; then
        error_exit "备份文件大小为0"
    fi
    
    # 检查gzip完整性
    if gzip -t "$BACKUP_FILE" 2>/dev/null; then
        log "备份文件完整性检查通过"
    else
        error_exit "备份文件损坏"
    fi
    
    # 显示备份大小
    SIZE_MB=$(echo "scale=2; $FILE_SIZE / 1024 / 1024" | bc)
    log "备份文件大小: ${SIZE_MB} MB"
}

rotation_backup() {
    log "清理过期备份(保留${RETENTION_DAYS}天)..."
    
    # 查找并删除过期备份
    find "$BACKUP_DIR" -name "${DB_NAME}_daily_*.sql.gz" -mtime +${RETENTION_DAYS} -delete
    
    # 统计保留的备份数量
    BACKUP_COUNT=$(find "$BACKUP_DIR" -name "${DB_NAME}_daily_*.sql.gz" | wc -l)
    log "当前保留备份数量: $BACKUP_COUNT"
}

show_summary() {
    log "========== 备份完成总结 =========="
    log "数据库: $DB_NAME"
    log "备份文件: $BACKUP_FILE"
    log "保留天数: $RETENTION_DAYS"
    log "总备份数量: $BACKUP_COUNT"
    log "==================================="
}

# ==================== 主程序 ====================

main() {
    log "========== 开始每日全量备份 =========="
    log "备份类型: mysqldump全量备份"
    
    # 记录开始时间
    START_TIME=$(date +%s)
    
    # 执行备份流程
    create_backup_dir
    check_mysql
    backup_database
    verify_backup
    rotation_backup
    
    # 计算耗时
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    log "备份耗时: ${DURATION}秒"
    
    show_summary
    
    log "========== 每日全量备份完成 =========="
}

# 执行主程序
main

exit 0
