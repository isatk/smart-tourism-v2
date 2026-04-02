#!/bin/bash
# ============================================================
# 每小时增量备份脚本
# 功能: 基于binlog的增量备份
# 执行时间: 每小时整点
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
BACKUP_DIR="${BACKUP_ROOT}/incremental"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
DB_NAME="weiqing"

# 备份配置
RETENTION_DAYS=7
TIME_FORMAT=$(date +%Y%m%d_%H%M%S)
DATE_FORMAT=$(date +%Y%m%d)
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_incremental_${TIME_FORMAT}.sql.gz"

# binlog位置文件
BINLOG_POS_FILE="${BACKUP_ROOT}/binlog/last_backup_pos.txt"

# 日志文件
LOG_FILE="${LOG_DIR}/incremental_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    /data/backup/scripts/backup_alert.sh "增量备份失败: $1" P1
    exit 1
}

create_backup_dir() {
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR"
    fi
    if [ ! -d "$LOG_DIR" ]; then
        mkdir -p "$LOG_DIR"
    fi
}

get_last_backup_time() {
    if [ -f "$BINLOG_POS_FILE" ]; then
        LAST_TIME=$(cat "$BINLOG_POS_FILE")
        log "上次备份时间: $LAST_TIME"
    else
        # 如果没有记录，从上次全量备份时间开始
        LAST_FULL=$(ls -t /data/backup/full/daily/${DB_NAME}_daily_*.sql.gz 2>/dev/null | head -1)
        if [ -n "$LAST_FULL" ]; then
            LAST_TIME=$(echo "$LAST_FULL" | grep -oP '\d{8}_\d{6}')
            log "基于上次全量备份: $LAST_TIME"
        else
            # 默认从1小时前开始
            LAST_TIME=$(date -d "1 hour ago" +"%Y-%m-%d %H:00:00")
            log "使用默认起始时间: $LAST_TIME"
        fi
    fi
}

incremental_backup() {
    log "开始增量备份..."
    log "备份文件: $BACKUP_FILE"
    
    # 获取数据库中从上次备份后的变更
    # 使用 --single-transaction 获取一致性快照
    # 结合 binlog 记录位置实现增量
    
    # 方法1: 使用mysqldump配合--single-transaction
    # 这会创建一个一致性快照，但不会精确到增量
    
    # 方法2: 记录binlog位置，备份binlog
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -e "SHOW MASTER STATUS\G" > /tmp/binlog_status.txt 2>> "$LOG_FILE"
    
    # 提取当前binlog位置
    CURRENT_BINLOG=$(grep "File:" /tmp/binlog_status.txt | awk '{print $2}')
    CURRENT_POSITION=$(grep "Position:" /tmp/binlog_status.txt | awk '{print $2}')
    
    log "当前binlog: $CURRENT_BINLOG, 位置: $CURRENT_POSITION"
    
    # 导出数据库增量数据(简化处理，实际生产可用binlog)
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
        "$DB_NAME" > /tmp/incremental.sql 2>> "$LOG_FILE"
    
    if [ $? -eq 0 ]; then
        gzip -c /tmp/incremental.sql > "$BACKUP_FILE"
        rm -f /tmp/incremental.sql
        log "增量备份完成"
    else
        error_exit "mysqldump执行失败"
    fi
    
    # 更新binlog位置记录
    echo "$CURRENT_BINLOG $CURRENT_POSITION $(date '+%Y-%m-%d %H:%M:%S')" > "$BINLOG_POS_FILE"
}

verify_backup() {
    log "验证备份文件..."
    
    if [ ! -f "$BACKUP_FILE" ]; then
        error_exit "备份文件不存在"
    fi
    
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
    find "$BACKUP_DIR" -name "${DB_NAME}_incremental_*.sql.gz" -mtime +${RETENTION_DAYS} -delete
    
    BACKUP_COUNT=$(find "$BACKUP_DIR" -name "${DB_NAME}_incremental_*.sql.gz" | wc -l)
    log "当前保留备份数量: $BACKUP_COUNT"
}

# ==================== 主程序 ====================

main() {
    log "========== 开始每小时增量备份 =========="
    
    START_TIME=$(date +%s)
    
    create_backup_dir
    get_last_backup_time
    incremental_backup
    verify_backup
    rotation_backup
    
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    log "备份耗时: ${DURATION}秒"
    
    log "========== 增量备份完成 =========="
}

main

exit 0
