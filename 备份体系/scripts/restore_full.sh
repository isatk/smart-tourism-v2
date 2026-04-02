#!/bin/bash
# ============================================================
# 全量恢复脚本
# 功能: 从全量备份恢复数据库
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
BACKUP_FULL="${BACKUP_ROOT}/full/daily"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"

# 默认数据库
DB_NAME="${2:-weiqing}"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d_%H%M%S)
LOG_FILE="${LOG_DIR}/restore_full_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    exit 1
}

usage() {
    echo "用法: $0 <备份文件路径|latest> [数据库名]"
    echo ""
    echo "示例:"
    echo "  $0 latest                    # 恢复最新备份到weiqing数据库"
    echo "  $0 latest weiqing_new       # 恢复最新备份到新数据库"
    echo "  $0 /path/to/backup.sql.gz    # 恢复指定备份文件"
    echo "  $0 /path/to/backup.sql.gz newdb  # 恢复到新数据库"
    exit 1
}

find_latest_backup() {
    log "查找最新备份..."
    
    # 查找每日全量备份
    LATEST=$(ls -t "${BACKUP_FULL}/${DB_NAME}"_daily_*.sql.gz 2>/dev/null | head -1)
    
    if [ -z "$LATEST" ]; then
        # 查找每周全量备份
        LATEST=$(ls -t "${BACKUP_ROOT}/full/weekly/${DB_NAME}"_weekly_*.sql.gz 2>/dev/null | head -1)
    fi
    
    if [ -z "$LATEST" ]; then
        error_exit "未找到备份文件"
    fi
    
    log "找到备份: $LATEST"
    echo "$LATEST"
}

confirm_restore() {
    log "========== 恢复确认 =========="
    log "数据库: $DB_NAME"
    log "备份文件: $BACKUP_FILE"
    log "==========================="
    
    if [ "$FORCE" != "yes" ]; then
        echo ""
        echo "⚠️  警告: 此操作将覆盖现有数据!"
        echo "按 Ctrl+C 取消，或等待5秒继续..."
        sleep 5
    fi
}

stop_services() {
    log "停止相关服务..."
    # 根据实际应用停止服务
    systemctl stop nginx 2>/dev/null || true
    systemctl stop node 2>/dev/null || true
}

backup_current() {
    log "备份当前数据库..."
    
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "USE $DB_NAME;" 2>/dev/null; then
        local backup_name="${DB_NAME}_pre_restore_$(date +%Y%m%d_%H%M%S).sql.gz"
        log "创建当前数据库备份: $backup_name"
        mysqldump -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            --single-transaction \
            --quick \
            "$DB_NAME" | gzip > "${BACKUP_ROOT}/full/pre_restore/${backup_name}"
    else
        log "当前数据库不存在，无需备份"
    fi
}

create_database() {
    log "创建数据库: $DB_NAME"
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
}

restore_database() {
    log "开始恢复数据库..."
    
    # 解压并恢复
    gunzip -c "$BACKUP_FILE" | mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        "$DB_NAME" 2>> "$LOG_FILE"
    
    if [ $? -eq 0 ]; then
        log "数据库恢复成功"
    else
        error_exit "数据库恢复失败"
    fi
}

verify_restore() {
    log "验证恢复结果..."
    
    # 检查数据库
    TABLE_COUNT=$(mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME';" 2>> "$LOG_FILE")
    
    log "数据库 $DB_NAME 包含 $TABLE_COUNT 个表"
    
    # 检查主要数据
    ROW_COUNT=$(mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        -N -e "SELECT SUM(TABLE_ROWS) FROM information_schema.tables WHERE table_schema='$DB_NAME';" 2>> "$LOG_FILE")
    
    log "数据库总行数(估算): $ROW_COUNT"
    
    # 连接测试
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "SELECT 1;" > /dev/null 2>&1; then
        log "MySQL连接正常"
    else
        log "警告: MySQL连接测试失败"
    fi
}

start_services() {
    log "启动相关服务..."
    systemctl start node 2>/dev/null || true
    systemctl start nginx 2>/dev/null || true
}

show_summary() {
    log "========== 恢复完成 =========="
    log "备份文件: $BACKUP_FILE"
    log "目标数据库: $DB_NAME"
    log "日志文件: $LOG_FILE"
    log "==========================="
}

# ==================== 主程序 ====================

# 参数解析
if [ $# -lt 1 ]; then
    usage
fi

BACKUP_INPUT="$1"

# 检查是否强制执行
if [ "$3" == "--force" ] || [ "$3" == "-f" ]; then
    FORCE="yes"
fi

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

if [ -n "$2" ]; then
    DB_NAME="$2"
fi

# 执行恢复流程
log "========== 开始全量恢复 =========="
START_TIME=$(date +%s)

confirm_restore
stop_services
# backup_current  # 可选：恢复前先备份当前数据
create_database
restore_database
verify_restore
start_services

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
log "恢复耗时: ${DURATION}秒"

show_summary

log "========== 全量恢复完成 =========="

exit 0
