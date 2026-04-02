#!/bin/bash
# ============================================================
# 恢复验证脚本
# 功能: 验证备份文件是否可用，执行恢复测试
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
LOG_DIR="${BACKUP_ROOT}/verify"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d_%H%M%S)
LOG_FILE="${LOG_DIR}/verify_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error_exit() {
    log "【错误】$1"
    exit 1
}

usage() {
    echo "用法: $0 [备份文件路径|latest] [test]"
    echo ""
    echo "示例:"
    echo "  $0 latest                    # 验证最新备份"
    echo "  $0 /path/to/backup.sql.gz   # 验证指定备份"
    echo "  $0 latest test              # 执行恢复测试"
    exit 1
}

find_latest_backup() {
    log "查找最新备份..."
    
    LATEST=$(ls -t "${BACKUP_ROOT}/full/daily/"*.sql.gz 2>/dev/null | head -1)
    
    if [ -z "$LATEST" ]; then
        LATEST=$(ls -t "${BACKUP_ROOT}/full/weekly/"*.sql.gz 2>/dev/null | head -1)
    fi
    
    if [ -z "$LATEST" ]; then
        error_exit "未找到备份文件"
    fi
    
    log "找到备份: $LATEST"
    echo "$LATEST"
}

verify_file_exists() {
    local backup_file="$1"
    
    if [ ! -f "$backup_file" ]; then
        error_exit "备份文件不存在: $backup_file"
    fi
    
    log "备份文件存在: $backup_file"
}

verify_file_size() {
    local backup_file="$1"
    
    FILE_SIZE=$(stat -c%s "$backup_file" 2>/dev/null || stat -f%z "$backup_file")
    
    if [ "$FILE_SIZE" -eq 0 ]; then
        error_exit "备份文件大小为0"
    fi
    
    SIZE_MB=$(echo "scale=2; $FILE_SIZE / 1024 / 1024" | bc)
    log "备份文件大小: ${SIZE_MB} MB"
}

verify_compression() {
    local backup_file="$1"
    
    log "检查压缩完整性..."
    
    if gzip -t "$backup_file" 2>> "$LOG_FILE"; then
        log "压缩文件完整性检查通过"
    else
        error_exit "备份文件损坏或不是有效的gzip文件"
    fi
}

verify_sql_content() {
    local backup_file="$1"
    
    log "检查SQL内容..."
    
    # 检查是否有SQL语句
    CONTENT_LINES=$(gunzip -c "$backup_file" | head -50 | grep -c "CREATE TABLE\|INSERT INTO\|-- MySQL dump")
    
    if [ "$CONTENT_LINES" -gt 0 ]; then
        log "SQL内容检查通过"
    else
        log "警告: SQL内容可能不正确"
    fi
    
    # 检查表数量
    TABLE_COUNT=$(gunzip -c "$backup_file" | grep -c "CREATE TABLE" || echo "0")
    log "备份中包含约 $TABLE_COUNT 个表"
}

verify_database_connection() {
    log "检查MySQL连接..."
    
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "SELECT 1;" > /dev/null 2>&1; then
        log "MySQL连接正常"
    else
        error_exit "MySQL连接失败"
    fi
}

test_restore() {
    local backup_file="$1"
    
    log "========== 执行恢复测试 =========="
    log "注意: 测试恢复不会破坏现有数据"
    
    # 创建测试数据库
    local test_db="backup_verify_test_$$"
    
    log "创建测试数据库: $test_db"
    mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" -e "CREATE DATABASE \`$test_db\` CHARACTER SET utf8mb4;"
    
    # 恢复测试
    log "执行测试恢复..."
    gunzip -c "$backup_file" | mysql -h "$MYSQL_HOST" \
        -P "$MYSQL_PORT" \
        -u "$MYSQL_USER" \
        -p"$MYSQL_PASS" \
        "$test_db" 2>> "$LOG_FILE"
    
    if [ $? -eq 0 ]; then
        log "测试恢复成功"
        
        # 验证数据
        local table_count=$(mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$test_db';")
        
        log "测试数据库包含 $table_count 个表"
        
        # 显示部分数据
        local tables=$(mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" \
            -N -e "SELECT table_name FROM information_schema.tables WHERE table_schema='$test_db' LIMIT 5;")
        
        log "前5个表:"
        echo "$tables"
        
        # 清理测试数据库
        log "清理测试数据库..."
        mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" -e "DROP DATABASE \`$test_db\`;"
        
        log "========== 恢复测试通过 =========="
        return 0
    else
        log "========== 恢复测试失败 =========="
        mysql -h "$MYSQL_HOST" \
            -P "$MYSQL_PORT" \
            -u "$MYSQL_USER" \
            -p"$MYSQL_PASS" -e "DROP DATABASE \`$test_db\`;" 2>/dev/null
        return 1
    fi
}

generate_report() {
    local backup_file="$1"
    local all_passed="$2"
    
    log "========== 验证报告 =========="
    log "备份文件: $backup_file"
    log "文件大小: ${SIZE_MB} MB"
    log "验证时间: $(date '+%Y-%m-%d %H:%M:%S')"
    
    if [ "$all_passed" == "yes" ]; then
        log "状态: ✅ 验证通过"
    else
        log "状态: ❌ 验证失败"
    fi
    
    log "==========================="
}

# ==================== 主程序 ====================

if [ $# -lt 1 ]; then
    usage
fi

BACKUP_INPUT="$1"
TEST_MODE="$2"

# 确定备份文件
if [ "$BACKUP_INPUT" == "latest" ]; then
    BACKUP_FILE=$(find_latest_backup)
else
    BACKUP_FILE="$BACKUP_INPUT"
fi

# 创建验证目录
mkdir -p "$LOG_DIR"

log "========== 开始备份验证 =========="

# 执行验证
ALL_PASSED="yes"

verify_file_exists "$BACKUP_FILE"
verify_file_size "$BACKUP_FILE"
verify_compression "$BACKUP_FILE"
verify_sql_content "$BACKUP_FILE"
verify_database_connection

# 如果指定了test参数，执行恢复测试
if [ "$TEST_MODE" == "test" ]; then
    if ! test_restore "$BACKUP_FILE"; then
        ALL_PASSED="no"
    fi
fi

generate_report "$BACKUP_FILE" "$ALL_PASSED"

log "========== 验证完成 =========="

if [ "$ALL_PASSED" == "yes" ]; then
    exit 0
else
    exit 1
fi
