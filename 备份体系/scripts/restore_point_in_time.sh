#!/bin/bash
# ============================================================
# 时间点恢复脚本
# 功能: 恢复到指定时间点的数据状态
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
DB_NAME="weiqing"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d_%H%M%S)
LOG_FILE="${LOG_DIR}/restore_pit_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    exit 1
}

usage() {
    echo "用法: $0 <目标时间> [备份类型]"
    echo ""
    echo "示例:"
    echo "  $0 \"2026-04-01 14:25:00\"           # 恢复到指定时间点"
    echo "  $0 \"2026-04-01 14:25:00\" daily     # 使用每日备份恢复"
    echo "  $0 \"2026-04-01 14:25:00\" weekly    # 使用每周备份恢复"
    exit 1
}

validate_time() {
    local time_str="$1"
    date -d "$time_str" +"%Y-%m-%d %H:%M:%S" > /dev/null 2>&1 || {
        error_exit "无效的时间格式: $time_str"
    }
}

find_full_backup_before() {
    local target_time="$1"
    local backup_type="${2:-daily}"
    
    log "查找目标时间之前的最新全量备份..."
    
    local BACKUP_DIR="${BACKUP_ROOT}/full/${backup_type}"
    local newest=""
    
    for f in $(ls -t "${BACKUP_DIR}/${DB_NAME}_${backup_type}_"*.sql.gz 2>/dev/null); do
        # 从文件名提取时间
        local file_time=$(echo "$f" | grep -oP '\d{8}_\d{6}')
        if [ -n "$file_time" ]; then
            local file_ts=$(date -d "${file_time:0:8} ${file_time:9:2}:${file_time:11:2}:${file_time:13:2}" +%s 2>/dev/null)
            local target_ts=$(date -d "$target_time" +%s 2>/dev/null)
            
            if [ -n "$file_ts" ] && [ -n "$target_ts" ] && [ "$file_ts" -le "$target_ts" ]; then
                newest="$f"
                break
            fi
        fi
    done
    
    if [ -z "$newest" ]; then
        error_exit "未找到合适的全量备份"
    fi
    
    log "找到全量备份: $newest"
    echo "$newest"
}

find_binlog_position() {
    local target_time="$1"
    local binlog_dir="${BACKUP_ROOT}/binlog"
    
    log "查找binlog位置: 目标时间 $target_time"
    
    # 目标时间的时间戳
    local target_ts=$(date -d "$target_time" +%s)
    
    # 遍历binlog文件
    local binlog_files=$(ls -t "${binlog_dir}"/mysql-bin.* 2>/dev/null)
    local found_pos=""
    local found_file=""
    
    for binlog in $binlog_files; do
        # 使用mysqlbinlog查找指定时间的position
        # 注意: 这需要实际的binlog文件
        if [ -f "$binlog" ]; then
            # 尝试获取目标时间对应的position
            pos=$(mysqlbinlog --stop-datetime="$target_time" "$binlog" 2>/dev/null | grep -E "^# at [0-9]+" | tail -1 | awk '{print $3}')
            if [ -n "$pos" ]; then
                found_pos="$pos"
                found_file="$binlog"
                break
            fi
        fi
    done
    
    if [ -z "$found_pos" ]; then
        log "警告: 无法精确定位binlog位置，使用默认position"
        found_pos=0
        found_file=$(ls -t "${binlog_dir}"/mysql-bin.* 2>/dev/null | head -1)
    fi
    
    log "Binlog位置: $found_file at $found_pos"
    echo "$found_file $found_pos"
}

restore_full_backup() {
    local full_backup="$1"
    log "恢复全量备份: $full_backup"
    
    local temp_db="${DB_NAME}_pit_$$"
    
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "CREATE DATABASE IF NOT EXISTS \`$temp_db\` CHARACTER SET utf8mb4;"
    
    gunzip -c "$full_backup" | mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        "$temp_db" 2>> "$LOG_FILE"
    
    if [ $? -eq 0 ]; then
        log "全量备份恢复成功"
    else
        error_exit "全量备份恢复失败"
    fi
}

apply_binlog() {
    local binlog_file="$1"
    local position="$2"
    local target_time="$3"
    local temp_db="${DB_NAME}_pit_$$"
    
    log "应用binlog: $binlog_file"
    
    # 应用binlog到目标时间点
    if [ "$position" == "0" ]; then
        mysqlbinlog "$binlog_file" | mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            "$temp_db" 2>> "$LOG_FILE"
    else
        mysqlbinlog --start-position="$position" --stop-datetime="$target_time" "$binlog_file" | mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            "$temp_db" 2>> "$LOG_FILE"
    fi
    
    if [ $? -eq 0 ]; then
        log "Binlog应用成功"
    else
        log "警告: Binlog应用可能有问题"
    fi
}

switch_database() {
    local temp_db="${DB_NAME}_pit_$$"
    log "切换数据库..."
    
    # 备份原数据库
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "USE $DB_NAME;" 2>/dev/null; then
        local pre_backup="${DB_NAME}_pre_pit_restore_$(date +%Y%m%d_%H%M%S).sql.gz"
        log "备份原数据库: $pre_backup"
        mysqldump -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            --single-transaction "$DB_NAME" | gzip > "${BACKUP_ROOT}/full/pre_restore/${pre_backup}"
        
        mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" -e "DROP DATABASE \`$DB_NAME\`;"
    fi
    
    # 创建目标数据库
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
    
    # 导出并导入
    mysqldump -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        --single-transaction "$temp_db" | mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" "$DB_NAME"
    
    # 清理临时数据库
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "DROP DATABASE \`$temp_db\`;"
    
    log "数据库切换完成"
}

show_usage_guide() {
    log "========== 时间点恢复说明 =========="
    log "已恢复到时间点: $TARGET_TIME"
    log ""
    log "⚠️  注意事项:"
    log "  1. 此恢复是基于binlog的时间点恢复"
    log "  2. 恢复后，目标时间点之后的数据将丢失"
    log "  3. 建议在维护窗口期进行此操作"
    log ""
    log "建议操作:"
    log "  1. 检查恢复后的数据完整性"
    log "  2. 通知相关人员数据已恢复到 $TARGET_TIME"
    log "  3. 记录此次恢复操作"
    log "==================================="
}

# ==================== 主程序 ====================

if [ $# -lt 1 ]; then
    usage
fi

TARGET_TIME="$1"
BACKUP_TYPE="${2:-daily}"

validate_time "$TARGET_TIME"

log "========== 开始时间点恢复 =========="
log "目标时间: $TARGET_TIME"
log "备份类型: $BACKUP_TYPE"

START_TIME=$(date +%s)

# 查找全量备份
FULL_BACKUP=$(find_full_backup_before "$TARGET_TIME" "$BACKUP_TYPE")

# 恢复全量备份
restore_full_backup "$FULL_BACKUP"

# 查找并应用binlog
BINLOG_INFO=$(find_binlog_position "$TARGET_TIME")
BINLOG_FILE=$(echo "$BINLOG_INFO" | awk '{print $1}')
BINLOG_POS=$(echo "$BINLOG_INFO" | awk '{print $2}')

apply_binlog "$BINLOG_FILE" "$BINLOG_POS" "$TARGET_TIME"

# 切换数据库
switch_database

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
log "恢复耗时: ${DURATION}秒"

show_usage_guide

log "========== 时间点恢复完成 =========="

exit 0
