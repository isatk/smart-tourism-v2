#!/bin/bash
# ============================================================
# 备份状态检查脚本
# 功能: 检查备份任务执行状态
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

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_FILE="${LOG_DIR}/status_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

usage() {
    echo "用法: $0 [json]"
    echo ""
    echo "示例:"
    echo "  $0      # 查看状态摘要"
    echo "  $0 json # JSON格式输出"
    exit 1
}

get_last_backup() {
    local backup_dir="$1"
    local pattern="$2"
    
    if [ -d "$backup_dir" ]; then
        local last=$(ls -t "${backup_dir}"/${pattern} 2>/dev/null | head -1)
        if [ -n "$last" ]; then
            local mtime=$(stat -c%y "$last" 2>/dev/null || stat -f%Sm -t%Y "$last" 2>/dev/null)
            local size=$(du -h "$last" 2>/dev/null | cut -f1)
            echo "$last|$size|$mtime"
        fi
    fi
}

check_daily_backup() {
    log "========== 每日全量备份状态 =========="
    
    local backup_dir="${BACKUP_ROOT}/full/daily"
    local info=$(get_last_backup "$backup_dir" "*.sql.gz")
    
    if [ -n "$info" ]; then
        local file=$(echo "$info" | cut -d'|' -f1)
        local size=$(echo "$info" | cut -d'|' -f2)
        local mtime=$(echo "$info" | cut -d'|' -f3)
        
        log "最后备份: $(basename "$file")"
        log "备份大小: $size"
        log "备份时间: $mtime"
        
        # 检查是否今天备份
        local today=$(date +%Y%m%d)
        if echo "$file" | grep -q "$today"; then
            log "状态: ✅ 今日已备份"
        else
            log "状态: ⚠️ 今日尚未备份"
        fi
    else
        log "状态: ❌ 未找到每日备份"
    fi
}

check_weekly_backup() {
    log "========== 每周全量备份状态 =========="
    
    local backup_dir="${BACKUP_ROOT}/full/weekly"
    local info=$(get_last_backup "$backup_dir" "*.sql.gz")
    
    if [ -n "$info" ]; then
        local file=$(echo "$info" | cut -d'|' -f1)
        local size=$(echo "$info" | cut -d'|' -f2)
        local mtime=$(echo "$info" | cut -d'|' -f3)
        
        log "最后备份: $(basename "$file")"
        log "备份大小: $size"
        log "备份时间: $mtime"
        
        # 检查是否本周备份
        local week=$(date +%V)
        if echo "$file" | grep -q "week_.*_$week"; then
            log "状态: ✅ 本周已备份"
        else
            log "状态: ⚠️ 本周尚未备份"
        fi
    else
        log "状态: ❌ 未找到每周备份"
    fi
}

check_xtrabackup() {
    log "========== XtraBackup状态 =========="
    
    local backup_dir="${BACKUP_ROOT}/full/xtrabackup"
    
    if [ -d "$backup_dir" ]; then
        local count=$(find "$backup_dir" -type d -name "xtrabackup_*" 2>/dev/null | wc -l)
        log "备份数量: $count"
        
        local last=$(ls -td "$backup_dir"/xtrabackup_* 2>/dev/null | head -1)
        if [ -n "$last" ]; then
            local mtime=$(stat -c%y "$last" 2>/dev/null || stat -f%Sm -t%Y "$last")
            local size=$(du -sh "$last" 2>/dev/null | cut -f1)
            log "最后备份: $(basename "$last")"
            log "备份大小: $size"
            log "备份时间: $mtime"
        fi
    else
        log "状态: ❌ 未找到XtraBackup备份"
    fi
}

check_incremental_backup() {
    log "========== 增量备份状态 =========="
    
    local backup_dir="${BACKUP_ROOT}/incremental"
    
    if [ -d "$backup_dir" ]; then
        local count=$(find "$backup_dir" -name "*.sql.gz" 2>/dev/null | wc -l)
        log "备份数量: $count"
        
        local last=$(ls -t "$backup_dir"/*.sql.gz 2>/dev/null | head -1)
        if [ -n "$last" ]; then
            local mtime=$(stat -c%y "$last" 2>/dev/null || stat -f%Sm -t%Y "$last")
            log "最后备份: $(basename "$last")"
            log "备份时间: $mtime"
        fi
        
        # 检查是否有最近1小时的备份
        local recent_count=$(find "$backup_dir" -name "*.sql.gz" -mmin -60 2>/dev/null | wc -l)
        if [ "$recent_count" -gt 0 ]; then
            log "状态: ✅ 最近1小时有备份"
        else
            log "状态: ⚠️ 最近1小时无备份"
        fi
    else
        log "状态: ❌ 未找到增量备份"
    fi
}

check_binlog_backup() {
    log "========== Binlog备份状态 =========="
    
    local backup_dir="${BACKUP_ROOT}/binlog"
    
    if [ -d "$backup_dir" ]; then
        local count=$(find "$backup_dir" -name "mysql-bin.*" 2>/dev/null | wc -l)
        local size=$(du -sh "$backup_dir" 2>/dev/null | cut -f1)
        log "binlog数量: $count"
        log "总大小: $size"
        
        local last=$(ls -t "$backup_dir"/mysql-bin.* 2>/dev/null | head -1)
        if [ -n "$last" ]; then
            local mtime=$(stat -c%y "$last" 2>/dev/null || stat -f%Sm -t%Y "$last")
            log "最后备份: $(basename "$last")"
            log "备份时间: $mtime"
        fi
    else
        log "状态: ❌ 未找到binlog备份"
    fi
}

check_mysql_status() {
    log "========== MySQL状态 =========="
    
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "SELECT 1;" > /dev/null 2>&1; then
        log "MySQL: ✅ 运行中"
        
        local db_size=$(mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" \
            -N -e "SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) FROM information_schema.tables WHERE table_schema='weiqing';")
        log "数据库大小: ${db_size:-0} MB"
        
        local table_count=$(mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" \
            -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='weiqing';")
        log "表数量: $table_count"
        
        local binlog=$(mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" \
            -N -e "SHOW MASTER STATUS\G" | grep "File:" | awk '{print $2}')
        log "当前binlog: $binlog"
    else
        log "MySQL: ❌ 连接失败"
    fi
}

check_storage() {
    log "========== 存储空间状态 =========="
    
    local backup_size=$(du -sh "$BACKUP_ROOT" 2>/dev/null | cut -f1)
    log "备份总大小: $backup_size"
    
    local usage=$(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $5}')
    local available=$(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $4}')
    log "使用率: $usage"
    log "可用空间: $available"
    
    # 提取百分比数值
    local usage_pct=$(echo "$usage" | sed 's/%//')
    if [ "$usage_pct" -gt 90 ]; then
        log "状态: 🚨 存储空间严重不足"
    elif [ "$usage_pct" -gt 80 ]; then
        log "状态: ⚠️ 存储空间不足"
    else
        log "状态: ✅ 存储空间充足"
    fi
}

output_json() {
    echo "{"
    echo "  \"timestamp\": \"$(date '+%Y-%m-%d %H:%M:%S')\","
    echo "  \"backup_root\": \"$BACKUP_ROOT\","
    echo "  \"daily\": {"
    echo "    \"last_backup\": \"$(ls -t "${BACKUP_ROOT}/full/daily"/*.sql.gz 2>/dev/null | head -1 | xargs -I{} basename {})\","
    echo "    \"count\": $(find "${BACKUP_ROOT}/full/daily" -name "*.sql.gz" 2>/dev/null | wc -l)"
    echo "  },"
    echo "  \"mysql\": {"
    echo "    \"connected\": true,"
    echo "    \"db_size_mb\": $(mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -N -e "SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) FROM information_schema.tables WHERE table_schema='weiqing';" 2>/dev/null || echo 0)"
    echo "  }"
    echo "}"
}

# ==================== 主程序 ====================

if [ "$1" == "json" ]; then
    output_json
    exit 0
fi

log "========== 备份状态检查 =========="
log "检查时间: $(date '+%Y-%m-%d %H:%M:%S')"

check_daily_backup
echo ""
check_weekly_backup
echo ""
check_xtrabackup
echo ""
check_incremental_backup
echo ""
check_binlog_backup
echo ""
check_mysql_status
echo ""
check_storage

log "========== 状态检查完成 =========="

exit 0
