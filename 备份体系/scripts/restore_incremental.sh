#!/bin/bash
# ============================================================
# 增量恢复脚本
# 功能: 从增量备份恢复数据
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
LOG_FILE="${LOG_DIR}/restore_incremental_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    exit 1
}

usage() {
    echo "用法: $0 <目标时间|latest>"
    echo ""
    echo "示例:"
    echo "  $0 latest                    # 恢复到最新增量点"
    echo "  $0 \"2026-04-01 15:30:00\"   # 恢复到指定时间"
    exit 1
}

find_full_backup() {
    log "查找最近的全量备份..."
    
    # 查找每日全量备份
    FULL_BACKUP=$(ls -t "${BACKUP_ROOT}/full/daily/${DB_NAME}"_daily_*.sql.gz 2>/dev/null | head -1)
    
    if [ -z "$FULL_BACKUP" ]; then
        # 查找每周全量备份
        FULL_BACKUP=$(ls -t "${BACKUP_ROOT}/full/weekly/${DB_NAME}"_weekly_*.sql.gz 2>/dev/null | head -1)
    fi
    
    if [ -z "$FULL_BACKUP" ]; then
        error_exit "未找到全量备份"
    fi
    
    log "找到全量备份: $FULL_BACKUP"
    echo "$FULL_BACKUP"
}

find_incremental_backups() {
    local target_time="$1"
    log "查找增量备份..."
    
    # 获取目标时间的时间戳
    if [ "$target_time" == "latest" ]; then
        TARGET_TS=$(date +%s)
    else
        TARGET_TS=$(date -d "$target_time" +%s 2>/dev/null) || {
            error_exit "无效的时间格式: $target_time"
        }
    fi
    
    # 查找在目标时间之前的增量备份
    INCREMENTAL_DIR="${BACKUP_ROOT}/incremental"
    INCR_FILES=""
    
    if [ -d "$INCREMENTAL_DIR" ]; then
        for f in $(ls -t "${INCREMENTAL_DIR}/${DB_NAME}"_incremental_*.sql.gz 2>/dev/null); do
            # 从文件名提取时间
            FILE_TIME=$(echo "$f" | grep -oP '\d{8}_\d{6}')
            if [ -n "$FILE_TIME" ]; then
                FILE_TS=$(date -d "${FILE_TIME:0:8} ${FILE_TIME:9:2}:${FILE_TIME:11:2}:${FILE_TIME:13:2}" +%s 2>/dev/null)
                if [ -n "$FILE_TS" ] && [ "$FILE_TS" -le "$TARGET_TS" ]; then
                    INCR_FILES="$INCR_FILES $f"
                fi
            fi
        done
    fi
    
    echo "$INCR_FILES"
}

restore_full_backup() {
    local full_backup="$1"
    log "恢复全量备份: $full_backup"
    
    # 创建临时数据库用于恢复
    local temp_db="${DB_NAME}_temp_$$"
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "CREATE DATABASE IF NOT EXISTS \`$temp_db\` CHARACTER SET utf8mb4;"
    
    # 解压并恢复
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

restore_incremental() {
    local incr_files="$1"
    local temp_db="${DB_NAME}_temp_$$"
    
    log "开始恢复增量备份..."
    
    for incr_file in $incr_files; do
        if [ -f "$incr_file" ]; then
            log "恢复增量: $incr_file"
            gunzip -c "$incr_file" | mysql -h "$MYSQL_HOST" \
                -P "$MYSQL_PORT" \
                -u "$MYSQL_USER" \
                -p"$MYSQL_PASS" \
                "$temp_db" 2>> "$LOG_FILE"
        fi
    done
    
    log "增量备份恢复完成"
}

switch_database() {
    local temp_db="${DB_NAME}_temp_$$"
    log "切换数据库..."
    
    # 备份原数据库(如果存在)
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "USE $DB_NAME;" 2>/dev/null; then
        local pre_backup="${DB_NAME}_pre_incr_restore_$(date +%Y%m%d_%H%M%S).sql.gz"
        log "备份原数据库到: $pre_backup"
        mysqldump -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            --single-transaction "$DB_NAME" | gzip > "${BACKUP_ROOT}/full/pre_restore/${pre_backup}"
        
        # 删除原数据库
        mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" -e "DROP DATABASE \`$DB_NAME\`;"
    fi
    
    # 重命名临时数据库
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "ALTER DATABASE \`$temp_db\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
    
    # 使用rename方式(如果支持)
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" <<-EOSQL
		CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
	EOSQL
    
    # 导出并导入
    mysqldump -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        --single-transaction "$temp_db" | mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" "$DB_NAME"
    
    # 删除临时数据库
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "DROP DATABASE \`$temp_db\`;"
    
    log "数据库切换完成"
}

verify_restore() {
    log "验证恢复结果..."
    
    TABLE_COUNT=$(mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME';")
    
    log "数据库 $DB_NAME 包含 $TABLE_COUNT 个表"
}

# ==================== 主程序 ====================

if [ $# -lt 1 ]; then
    usage
fi

TARGET_TIME="$1"

log "========== 开始增量恢复 =========="
log "目标时间: $TARGET_TIME"

START_TIME=$(date +%s)

# 查找全量备份
FULL_BACKUP=$(find_full_backup)

# 查找增量备份
INCR_FILES=$(find_incremental_backups "$TARGET_TIME")

# 恢复
restore_full_backup "$FULL_BACKUP"
restore_incremental "$INCR_FILES"
switch_database
verify_restore

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
log "恢复耗时: ${DURATION}秒"

log "========== 增量恢复完成 =========="

exit 0
