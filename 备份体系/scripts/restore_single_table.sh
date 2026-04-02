#!/bin/bash
# ============================================================
# 单表恢复脚本
# 功能: 从备份中恢复单个数据表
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
LOG_FILE="${LOG_DIR}/restore_table_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    exit 1
}

usage() {
    echo "用法: $0 <备份文件|latest> <表名> [目标数据库]"
    echo ""
    echo "示例:"
    echo "  $0 latest wp_posts                    # 从最新备份恢复wp_posts表到weiqing"
    echo "  $0 latest wp_posts weiqing_new        # 恢复到新数据库"
    echo "  $0 /path/to/backup.sql.gz wp_posts   # 从指定备份恢复"
    exit 1
}

find_latest_backup() {
    log "查找最新备份..."
    
    LATEST=$(ls -t "${BACKUP_ROOT}/full/daily/${DB_NAME}"_daily_*.sql.gz 2>/dev/null | head -1)
    
    if [ -z "$LATEST" ]; then
        LATEST=$(ls -t "${BACKUP_ROOT}/full/weekly/${DB_NAME}"_weekly_*.sql.gz 2>/dev/null | head -1)
    fi
    
    if [ -z "$LATEST" ]; then
        error_exit "未找到备份文件"
    fi
    
    log "找到备份: $LATEST"
    echo "$LATEST"
}

validate_table_name() {
    local table="$1"
    # 简单的表名验证
    if [[ ! "$table" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
        error_exit "无效的表名: $table"
    fi
}

extract_table() {
    local backup_file="$1"
    local table_name="$2"
    local target_db="$3"
    
    log "从备份中提取表: $table_name"
    
    # 创建临时数据库
    local temp_db="temp_restore_$$"
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "CREATE DATABASE IF NOT EXISTS \`$temp_db\` CHARACTER SET utf8mb4;"
    
    # 恢复整个备份到临时数据库
    log "恢复备份到临时数据库..."
    gunzip -c "$backup_file" | mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        "$temp_db" 2>> "$LOG_FILE"
    
    if [ $? -ne 0 ]; then
        error_exit "备份恢复到临时数据库失败"
    fi
    
    # 检查表是否存在
    local table_exists=$(mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$temp_db' AND table_name='$table_name';")
    
    if [ "$table_exists" -eq 0 ]; then
        log "警告: 表 '$table_name' 在备份中不存在"
        log "可选的表:"
        mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            -N -e "SELECT table_name FROM information_schema.tables WHERE table_schema='$temp_db' LIMIT 20;"
        
        mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" -e "DROP DATABASE \`$temp_db\`;"
        error_exit "表 '$table_name' 不存在于备份中"
    fi
    
    # 导出表
    log "导出表 $table_name..."
    mysqldump -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        --single-transaction \
        "$temp_db" "$table_name" > "/tmp/${table_name}_restore.sql" 2>> "$LOG_FILE"
    
    # 清理临时数据库
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "DROP DATABASE \`$temp_db\`;"
    
    log "表已导出到: /tmp/${table_name}_restore.sql"
}

restore_table() {
    local table_name="$1"
    local target_db="$2"
    
    log "恢复表到数据库: $target_db"
    
    # 确保目标数据库存在
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "CREATE DATABASE IF NOT EXISTS \`$target_db\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
    
    # 备份原表(如果存在)
    local table_exists=$(mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$target_db' AND table_name='$table_name';")
    
    if [ "$table_exists" -gt 0 ]; then
        log "备份现有表..."
        mysqldump -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            "$target_db" "$table_name" > "/tmp/${table_name}_backup_$(date +%Y%m%d_%H%M%S).sql"
        
        log "删除现有表..."
        mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" -e "DROP TABLE \`$target_db\`.\`$table_name\`;"
    fi
    
    # 恢复表
    log "导入表..."
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        "$target_db" < "/tmp/${table_name}_restore.sql" 2>> "$LOG_FILE"
    
    # 清理临时文件
    rm -f "/tmp/${table_name}_restore.sql"
    
    if [ $? -eq 0 ]; then
        log "表恢复成功"
    else
        error_exit "表恢复失败"
    fi
}

verify_table() {
    local table_name="$1"
    local target_db="$2"
    
    log "验证表..."
    
    local row_count=$(mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -N -e "SELECT COUNT(*) FROM \`$target_db\`.\`$table_name\`;" 2>> "$LOG_FILE")
    
    log "表 $table_name 包含 $row_count 行数据"
    
    # 显示表结构
    log "表结构:"
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "DESC \`$target_db\`.\`$table_name\`;" 2>> "$LOG_FILE"
}

# ==================== 主程序 ====================

if [ $# -lt 2 ]; then
    usage
fi

BACKUP_INPUT="$1"
TABLE_NAME="$2"
TARGET_DB="${3:-weiqing}"

validate_table_name "$TABLE_NAME"

# 确定备份文件
if [ "$BACKUP_INPUT" == "latest" ]; then
    BACKUP_FILE=$(find_latest_backup)
else
    if [ -f "$BACKUP_INPUT" ]; then
        BACKUP_FILE="$BACKUP_INPUT"
    else
        error_exit "备份文件不存在: $BACKUP_INPUT"
    fi
fi

log "========== 开始单表恢复 =========="
log "表名: $TABLE_NAME"
log "目标数据库: $TARGET_DB"
log "备份文件: $BACKUP_FILE"

START_TIME=$(date +%s)

extract_table "$BACKUP_FILE" "$TABLE_NAME" "$TARGET_DB"
restore_table "$TABLE_NAME" "$TARGET_DB"
verify_table "$TABLE_NAME" "$TARGET_DB"

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
log "恢复耗时: ${DURATION}秒"

log "========== 单表恢复完成 =========="

exit 0
