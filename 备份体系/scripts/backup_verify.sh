#!/bin/bash
# ============================================================
# 备份校验脚本
# 功能: 定期校验备份文件的完整性
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
LOG_DIR="${BACKUP_ROOT}/logs"
VERIFY_DIR="${BACKUP_ROOT}/verify"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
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
    echo "用法: $0 [daily|weekly|all|report]"
    echo ""
    echo "示例:"
    echo "  $0         # 校验所有备份"
    echo "  $0 daily   # 只校验每日备份"
    echo "  $0 report  # 生成校验报告"
    exit 1
}

check_mysql() {
    log "检查MySQL连接..."
    
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" -e "SELECT 1;" > /dev/null 2>&1; then
        log "MySQL连接正常"
        return 0
    else
        log "警告: MySQL连接失败"
        return 1
    fi
}

verify_file() {
    local file="$1"
    local result="OK"
    
    if [ ! -f "$file" ]; then
        echo "文件不存在"
        return 1
    fi
    
    # 检查文件大小
    local size=$(stat -c%s "$file" 2>/dev/null || stat -f%z "$file")
    if [ "$size" -eq 0 ]; then
        echo "文件大小为0"
        return 1
    fi
    
    # 检查gzip完整性
    if ! gzip -t "$file" 2>/dev/null; then
        echo "压缩文件损坏"
        return 1
    fi
    
    # 检查SQL内容
    local content=$(gunzip -c "$file" | head -5 | grep -c "MySQL dump\|CREATE TABLE")
    if [ "$content" -eq 0 ]; then
        echo "SQL内容可能损坏"
        return 1
    fi
    
    echo "OK"
    return 0
}

verify_daily_backups() {
    log "========== 校验每日全量备份 =========="
    
    local backup_dir="${BACKUP_ROOT}/full/daily"
    local total=0
    local passed=0
    local failed=0
    
    for backup in $(ls -t "$backup_dir"/*.sql.gz 2>/dev/null | head -5); do
        total=$((total + 1))
        local result=$(verify_file "$backup")
        
        if [ $? -eq 0 ]; then
            passed=$((passed + 1))
            log "✅ $(basename "$backup"): $result"
        else
            failed=$((failed + 1))
            log "❌ $(basename "$backup"): $result"
        fi
    done
    
    log "每日备份: $passed/$total 通过"
    
    if [ "$failed" -gt 0 ]; then
        return 1
    fi
    return 0
}

verify_weekly_backups() {
    log "========== 校验每周全量备份 =========="
    
    local backup_dir="${BACKUP_ROOT}/full/weekly"
    local total=0
    local passed=0
    local failed=0
    
    for backup in $(ls -t "$backup_dir"/*.sql.gz 2>/dev/null | head -4); do
        total=$((total + 1))
        local result=$(verify_file "$backup")
        
        if [ $? -eq 0 ]; then
            passed=$((passed + 1))
            log "✅ $(basename "$backup"): $result"
        else
            failed=$((failed + 1))
            log "❌ $(basename "$backup"): $result"
        fi
    done
    
    log "每周备份: $passed/$total 通过"
    
    if [ "$failed" -gt 0 ]; then
        return 1
    fi
    return 0
}

verify_incremental_backups() {
    log "========== 校验增量备份 =========="
    
    local backup_dir="${BACKUP_ROOT}/incremental"
    local total=0
    local passed=0
    local failed=0
    
    for backup in $(ls -t "$backup_dir"/*.sql.gz 2>/dev/null | head -10); do
        total=$((total + 1))
        local result=$(verify_file "$backup")
        
        if [ $? -eq 0 ]; then
            passed=$((passed + 1))
            log "✅ $(basename "$backup"): $result"
        else
            failed=$((failed + 1))
            log "❌ $(basename "$backup"): $result"
        fi
    done
    
    log "增量备份: $passed/$total 通过"
    
    if [ "$failed" -gt 0 ]; then
        return 1
    fi
    return 0
}

verify_database_consistency() {
    log "========== 数据库一致性检查 =========="
    
    if ! check_mysql; then
        log "跳过数据库一致性检查"
        return 1
    fi
    
    # 检查表数量
    local table_count=$(mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" \
        -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='weiqing';")
    
    log "数据库 weiqing 包含 $table_count 个表"
    
    # 检查是否可以正常查询
    if mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" \
        -e "CHECK TABLE \`weiqing\`.\`users\`;" > /dev/null 2>&1; then
        log "数据库一致性检查通过"
        return 0
    else
        log "警告: 数据库一致性检查发现问题"
        return 1
    fi
}

generate_report() {
    local report_file="${VERIFY_DIR}/report_${DATE_FORMAT}.html"
    
    mkdir -p "$VERIFY_DIR"
    
    cat > "$report_file" <<-EOF
	<!DOCTYPE html>
	<html>
	<head>
	    <meta charset="UTF-8">
	    <title>备份校验报告 - ${DATE_FORMAT}</title>
	    <style>
	        body { font-family: Arial, sans-serif; margin: 20px; }
	        h1 { color: #333; }
	        table { border-collapse: collapse; width: 100%; }
	        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
	        th { background-color: #4CAF50; color: white; }
	        .pass { color: green; }
	        .fail { color: red; }
	    </style>
	</head>
	<body>
	    <h1>备份校验报告</h1>
	    <p>生成时间: $(date '+%Y-%m-%d %H:%M:%S')</p>
	    <h2>校验结果摘要</h2>
	    <table>
	        <tr>
	            <th>备份类型</th>
	            <th>总数</th>
	            <th>通过</th>
	            <th>失败</th>
	            <th>状态</th>
	        </tr>
	        <tr>
	            <td>每日全量备份</td>
	            <td>${total_daily:-0}</td>
	            <td>${passed_daily:-0}</td>
	            <td>${failed_daily:-0}</td>
	            <td class="\${failed_daily:-0}>0?fail:pass\">\${failed_daily:-0}>0?失败:通过</td>
	        </tr>
	    </table>
	    <h2>详细信息</h2>
	    <pre>$(cat "$LOG_FILE")</pre>
	</body>
	</html>
	EOF
    
    log "校验报告已生成: $report_file"
}

# ==================== 主程序 ====================

BACKUP_TYPE="${1:-all}"

log "========== 开始备份校验 =========="
log "校验类型: $BACKUP_TYPE"

START_TIME=$(date +%s)

# 创建目录
mkdir -p "$LOG_DIR"
mkdir -p "$VERIFY_DIR"

ALL_PASSED=0

case "$BACKUP_TYPE" in
    daily)
        verify_daily_backups || ALL_PASSED=1
        ;;
    weekly)
        verify_weekly_backups || ALL_PASSED=1
        ;;
    incremental)
        verify_incremental_backups || ALL_PASSED=1
        ;;
    all)
        verify_daily_backups || ALL_PASSED=1
        verify_weekly_backups || ALL_PASSED=1
        verify_incremental_backups || ALL_PASSED=1
        verify_database_consistency || ALL_PASSED=1
        ;;
    report)
        generate_report
        ;;
    *)
        usage
        ;;
esac

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
log "校验耗时: ${DURATION}秒"

log "========== 备份校验完成 =========="

exit $ALL_PASSED
