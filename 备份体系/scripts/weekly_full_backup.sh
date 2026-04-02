#!/bin/bash
# ============================================================
# 每周全量备份脚本
# 功能: 使用mysqldump进行每周完整备份，保留90天
# 执行时间: 每周一凌晨3:00
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
BACKUP_DIR="${BACKUP_ROOT}/full/weekly"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
DB_NAME="weiqing"

# 备份配置
RETENTION_DAYS=90
YEAR=$(date +%Y)
WEEK=$(date +%V)
TIME_FORMAT=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_weekly_${YEAR}_${WEEK}_${TIME_FORMAT}.sql.gz"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_FILE="${LOG_DIR}/weekly_full_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    /data/backup/scripts/backup_alert.sh "每周全量备份失败: $1" P1
    exit 1
}

check_mysql() {
    log "检查MySQL连接..."
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "SELECT 1;" > /dev/null 2>&1; then
        log "MySQL连接正常"
    else
        error_exit "MySQL连接失败"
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
    log "开始每周全量备份..."
    log "备份文件: $BACKUP_FILE"
    
    # 执行mysqldump备份(完整备份，包含所有选项)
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
        --flush-logs \
        --all-databases > /tmp/weekly_full_backup.sql 2>> "$LOG_FILE"
    
    if [ $? -ne 0 ]; then
        error_exit "mysqldump执行失败"
    fi
    
    # 压缩备份
    gzip -c /tmp/weekly_full_backup.sql > "$BACKUP_FILE"
    rm -f /tmp/weekly_full_backup.sql
    
    if [ -f "$BACKUP_FILE" ]; then
        log "备份完成"
    else
        error_exit "备份文件创建失败"
    fi
}

verify_backup() {
    log "验证备份文件..."
    
    FILE_SIZE=$(stat -c%s "$BACKUP_FILE" 2>/dev/null || stat -f%z "$BACKUP_FILE")
    if [ "$FILE_SIZE" -eq 0 ]; then
        error_exit "备份文件大小为0"
    fi
    
    if gzip -t "$BACKUP_FILE" 2>/dev/null; then
        log "备份文件完整性检查通过"
    else
        error_exit "备份文件损坏"
    fi
    
    SIZE_MB=$(echo "scale=2; $FILE_SIZE / 1024 / 1024" | bc)
    log "备份文件大小: ${SIZE_MB} MB"
}

rotation_backup() {
    log "清理过期备份(保留${RETENTION_DAYS}天)..."
    find "$BACKUP_DIR" -name "${DB_NAME}_weekly_*.sql.gz" -mtime +${RETENTION_DAYS} -delete
    
    BACKUP_COUNT=$(find "$BACKUP_DIR" -name "${DB_NAME}_weekly_*.sql.gz" | wc -l)
    log "当前保留备份数量: $BACKUP_COUNT"
}

# ==================== 主程序 ====================

main() {
    log "========== 开始每周全量备份 =========="
    log "备份类型: 每周全量备份"
    log "年: $YEAR, 周: $WEEK"
    
    START_TIME=$(date +%s)
    
    create_backup_dir
    check_mysql
    backup_database
    verify_backup
    rotation_backup
    
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    log "备份耗时: ${DURATION}秒"
    
    log "========== 每周全量备份完成 =========="
}

main

exit 0
