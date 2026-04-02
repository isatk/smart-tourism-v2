#!/bin/bash
# ============================================================
# binlog备份脚本
# 功能: 备份MySQL binlog文件，用于时间点恢复
# 执行时间: 每5分钟
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
BACKUP_DIR="${BACKUP_ROOT}/binlog"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"

# binlog源目录
MYSQL_BINLOG_DIR="/var/lib/mysql"

# 备份配置
RETENTION_DAYS=7
POS_FILE="${BACKUP_DIR}/binlog_pos.txt"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_FILE="${LOG_DIR}/binlog_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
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

get_current_binlog() {
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -e "SHOW BINARY LOGS;" > /tmp/binlog_list.txt 2>> "$LOG_FILE"
    
    if [ $? -ne 0 ]; then
        error_exit "获取binlog列表失败"
    fi
}

backup_binlog() {
    log "开始binlog备份..."
    
    # 获取当前binlog位置
    get_current_binlog
    
    # 读取上次备份的位置
    if [ -f "$POS_FILE" ]; then
        LAST_BINLOG=$(awk '{print $1}' "$POS_FILE")
        LAST_POS=$(awk '{print $2}' "$POS_FILE")
        log "上次备份位置: $LAST_BINLOG at $LAST_POS"
    else
        # 首次备份，从第一个binlog开始
        LAST_BINLOG=""
        LAST_POS=0
        log "首次binlog备份"
    fi
    
    # 备份新的binlog文件
    BACKUP_COUNT=0
    
    while IFS= read -r line; do
        BINLOG_NAME=$(echo "$line" | awk '{print $2}')
        
        # 跳过上次已备份的binlog
        if [ -n "$LAST_BINLOG" ] && [ "$BINLOG_NAME" == "$LAST_BINLOG" ]; then
            # 如果是同一个binlog，只备份新位置之后的内容
            if [ -f "${MYSQL_BINLOG_DIR}/${BINLOG_NAME}" ]; then
                # 计算偏移量并复制
                tail -c +$((LAST_POS + 1)) "${MYSQL_BINLOG_DIR}/${BINLOG_NAME}" > "${BACKUP_DIR}/${BINLOG_NAME}.partial" 2>/dev/null || true
                if [ -f "${BACKUP_DIR}/${BINLOG_NAME}.partial" ] && [ -s "${BACKUP_DIR}/${BINLOG_NAME}.partial" ]; then
                    mv "${BACKUP_DIR}/${BINLOG_NAME}.partial" "${BACKUP_DIR}/${BINLOG_NAME}"
                    log "备份binlog: $BINLOG_NAME (续)"
                    ((BACKUP_COUNT++))
                fi
            fi
            LAST_BINLOG=""  # 标记已处理
        elif [ -n "$LAST_BINLOG" ] && [ "$BINLOG_NAME" \< "$LAST_BINLOG" ]; then
            # 这个binlog已经备份过了，跳过
            continue
        else
            # 备份新的binlog
            if [ -f "${MYSQL_BINLOG_DIR}/${BINLOG_NAME}" ]; then
                cp "${MYSQL_BINLOG_DIR}/${BINLOG_NAME}" "${BACKUP_DIR}/${BINLOG_NAME}"
                log "备份binlog: $BINLOG_NAME"
                ((BACKUP_COUNT++))
            fi
        fi
    done < <(tail -n +2 /tmp/binlog_list.txt)
    
    # 更新备份位置记录
    CURRENT_BINLOG=$(tail -n 1 /tmp/binlog_list.txt | awk '{print $2}')
    CURRENT_SIZE=$(stat -c%s "${MYSQL_BINLOG_DIR}/${CURRENT_BINLOG}" 2>/dev/null || stat -f%z "${MYSQL_BINLOG_DIR}/${CURRENT_BINLOG}")
    echo "$CURRENT_BINLOG $CURRENT_SIZE $(date '+%Y-%m-%d %H:%M:%S')" > "$POS_FILE"
    
    log "本次备份binlog文件数量: $BACKUP_COUNT"
}

rotation_binlog() {
    log "清理过期binlog备份(保留${RETENTION_DAYS}天)..."
    find "$BACKUP_DIR" -name "mysql-bin.*" -mtime +${RETENTION_DAYS} -delete
    
    BINLOG_COUNT=$(find "$BACKUP_DIR" -name "mysql-bin.*" | wc -l)
    log "当前保留binlog文件数量: $BINLOG_COUNT"
}

show_status() {
    TOTAL_SIZE=$(du -sh "$BACKUP_DIR" 2>/dev/null | cut -f1)
    log "binlog备份目录大小: $TOTAL_SIZE"
}

# ==================== 主程序 ====================

main() {
    log "========== 开始binlog备份 =========="
    
    create_backup_dir
    backup_binlog
    rotation_binlog
    show_status
    
    log "========== binlog备份完成 =========="
}

main

exit 0
