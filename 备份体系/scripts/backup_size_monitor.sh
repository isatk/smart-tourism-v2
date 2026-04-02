#!/bin/bash
# ============================================================
# 备份大小监控脚本
# 功能: 监控备份文件大小变化
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
LOG_DIR="${BACKUP_ROOT}/logs"

# 监控目录
MONITOR_DIRS=(
    "${BACKUP_ROOT}/full/daily"
    "${BACKUP_ROOT}/full/weekly"
    "${BACKUP_ROOT}/full/xtrabackup"
    "${BACKUP_ROOT}/incremental"
    "${BACKUP_ROOT}/binlog"
)

# 大小阈值(MB)
THRESHOLD_WARNING_MB=500
THRESHOLD_CRITICAL_MB=1000

# 存储阈值(百分比)
STORAGE_WARNING_PERCENT=80
STORAGE_CRITICAL_PERCENT=90

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_FILE="${LOG_DIR}/size_monitor_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

usage() {
    echo "用法: $0 [stats|report|set_threshold]"
    echo ""
    echo "示例:"
    echo "  $0              # 执行大小监控"
    echo "  $0 stats        # 查看存储统计"
    echo "  $0 report       # 生成详细报告"
    echo "  $0 set_threshold 500M  # 设置警告阈值"
    exit 1
}

get_dir_size() {
    local dir="$1"
    if [ -d "$dir" ]; then
        du -sb "$dir" 2>/dev/null | awk '{print $1}'
    else
        echo "0"
    fi
}

get_file_count() {
    local dir="$1"
    if [ -d "$dir" ]; then
        find "$dir" -type f 2>/dev/null | wc -l
    else
        echo "0"
    fi
}

format_size() {
    local bytes="$1"
    
    if [ "$bytes" -gt 1073741824 ]; then
        echo "$(echo "scale=2; $bytes / 1073741824" | bc) GB"
    elif [ "$bytes" -gt 1048576 ]; then
        echo "$(echo "scale=2; $bytes / 1048576" | bc) MB"
    elif [ "$bytes" -gt 1024 ]; then
        echo "$(echo "scale=2; $bytes / 1024" | bc) KB"
    else
        echo "$bytes B"
    fi
}

check_storage_space() {
    log "========== 存储空间检查 =========="
    
    local usage=$(df "$BACKUP_ROOT" | awk 'NR==2 {print $5}' | sed 's/%//')
    local available=$(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $4}')
    local total=$(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $2}')
    
    log "磁盘使用率: ${usage}%"
    log "总空间: $total"
    log "可用空间: $available"
    
    if [ "$usage" -gt "$STORAGE_CRITICAL_PERCENT" ]; then
        log "🚨 严重: 存储空间不足，使用率 ${usage}%"
        /data/backup/scripts/backup_alert.sh "存储空间严重不足，使用率${usage}%" P0
        return 1
    elif [ "$usage" -gt "$STORAGE_WARNING_PERCENT" ]; then
        log "⚠️ 警告: 存储空间接近上限，使用率 ${usage}%"
        /data/backup/scripts/backup_alert.sh "存储空间不足，使用率${usage}%" P2
        return 1
    else
        log "✅ 存储空间正常"
        return 0
    fi
}

check_directory_sizes() {
    log "========== 备份目录大小 =========="
    
    local total_size=0
    local issues=0
    
    for dir in "${MONITOR_DIRS[@]}"; do
        local dirname=$(basename "$dir")
        local size=$(get_dir_size "$dir")
        local count=$(get_file_count "$dir")
        local formatted_size=$(format_size "$size")
        
        total_size=$((total_size + size))
        
        # 检查大小是否超过阈值
        local size_mb=$((size / 1048576))
        
        if [ "$size_mb" -gt "$THRESHOLD_CRITICAL_MB" ]; then
            log "🚨 $dirname: $formatted_size ($count 个文件) - 严重超标"
            issues=$((issues + 1))
        elif [ "$size_mb" -gt "$THRESHOLD_WARNING_MB" ]; then
            log "⚠️ $dirname: $formatted_size ($count 个文件) - 超标"
            issues=$((issues + 1))
        else
            log "✅ $dirname: $formatted_size ($count 个文件)"
        fi
    done
    
    log "-----------"
    log "总计: $(format_size "$total_size")"
    
    if [ "$issues" -gt 0 ]; then
        log "发现 $issues 个目录超过阈值"
        return 1
    fi
    
    return 0
}

check_recent_backup_sizes() {
    log "========== 最近备份大小检查 =========="
    
    # 检查最近24小时的每日备份
    local recent_daily=$(find "${BACKUP_ROOT}/full/daily" -name "*.sql.gz" -mtime -1 2>/dev/null | head -1)
    
    if [ -n "$recent_daily" ]; then
        local size=$(stat -c%s "$recent_daily" 2>/dev/null || stat -f%z "$recent_daily")
        local formatted_size=$(format_size "$size")
        local size_mb=$((size / 1048576))
        
        log "最近每日备份: $(basename "$recent_daily")"
        log "大小: $formatted_size"
        
        # 检查是否异常小(可能备份不完整)
        if [ "$size_mb" -lt 1 ]; then
            log "⚠️ 警告: 备份文件过小，可能不完整"
            /data/backup/scripts/backup_alert.sh "每日全量备份异常: 文件过小(${formatted_size})" P2
            return 1
        fi
        
        # 检查是否异常大
        if [ "$size_mb" -gt 100 ]; then
            log "⚠️ 警告: 备份文件较大(${formatted_size})，请确认"
        fi
    else
        log "⚠️ 警告: 未找到最近24小时的每日备份"
    fi
    
    # 检查增量备份
    local recent_incr=$(find "${BACKUP_ROOT}/incremental" -name "*.sql.gz" -mtime -1 2>/dev/null | head -1)
    
    if [ -n "$recent_incr" ]; then
        local size=$(stat -c%s "$recent_incr" 2>/dev/null || stat -f%z "$recent_incr")
        local formatted_size=$(format_size "$size")
        local size_mb=$((size / 1048576))
        
        log "最近增量备份: $(basename "$recent_incr")"
        log "大小: $formatted_size"
        
        if [ "$size_mb" -lt 1 ]; then
            log "⚠️ 警告: 增量备份文件过小"
        fi
    fi
    
    return 0
}

show_stats() {
    echo ""
    echo "========== 备份存储统计 =========="
    echo ""
    
    # 总览
    echo "📊 总体统计:"
    echo "  备份根目录: $BACKUP_ROOT"
    echo "  总大小: $(du -sh "$BACKUP_ROOT" 2>/dev/null | cut -f1)"
    echo "  磁盘使用率: $(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $5}')"
    echo ""
    
    # 各目录统计
    echo "📁 各备份目录:"
    printf "  %-20s %10s %8s\n" "目录" "大小" "文件数"
    echo "  ------------------------------------------------"
    
    for dir in "${MONITOR_DIRS[@]}"; do
        if [ -d "$dir" ]; then
            local name=$(basename "$dir")
            local size=$(du -sh "$dir" 2>/dev/null | cut -f1)
            local count=$(find "$dir" -type f 2>/dev/null | wc -l)
            printf "  %-20s %10s %8d\n" "$name" "$size" "$count"
        fi
    done
    
    echo ""
    
    # 最新备份信息
    echo "🕐 最新备份:"
    
    echo "  每日备份:"
    local last_daily=$(ls -t "${BACKUP_ROOT}/full/daily"/*.sql.gz 2>/dev/null | head -1)
    if [ -n "$last_daily" ]; then
        echo "    文件: $(basename "$last_daily")"
        echo "    大小: $(du -h "$last_daily" | cut -f1)"
        echo "    时间: $(stat -c%y "$last_daily" 2>/dev/null | cut -d. -f1 || stat -f%Sm -t"%Y-%m-%d %H:%M:%S" "$last_daily")"
    else
        echo "    无"
    fi
    
    echo ""
    echo "=================================="
}

generate_report() {
    local report_file="${BACKUP_ROOT}/reports/size_report_${DATE_FORMAT}.html"
    
    mkdir -p "${BACKUP_ROOT}/reports"
    
    log "生成大小监控报告: $report_file"
    
    cat > "$report_file" <<-EOF
	<!DOCTYPE html>
	<html>
	<head>
	    <meta charset="UTF-8">
	    <title>备份大小监控报告 - ${DATE_FORMAT}</title>
	    <style>
	        body { font-family: Arial, sans-serif; margin: 20px; }
	        h1 { color: #333; }
	        table { border-collapse: collapse; width: 100%; margin: 20px 0; }
	        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
	        th { background-color: #4CAF50; color: white; }
	        .warning { background-color: #fff3cd; }
	        .critical { background-color: #f8d7da; }
	    </style>
	</head>
	<body>
	    <h1>📊 备份大小监控报告</h1>
	    <p>生成时间: $(date '+%Y-%m-%d %H:%M:%S')</p>
	    
	    <h2>存储空间</h2>
	    <p>总大小: $(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $2}')</p>
	    <p>使用率: $(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $5}')</p>
	    <p>可用空间: $(df -h "$BACKUP_ROOT" | awk 'NR==2 {print $4}')</p>
	    
	    <h2>各目录统计</h2>
	    <table>
	        <tr>
	            <th>目录</th>
	            <th>大小</th>
	            <th>文件数</th>
	        </tr>
	EOF
    
    for dir in "${MONITOR_DIRS[@]}"; do
        if [ -d "$dir" ]; then
            local name=$(basename "$dir")
            local size=$(du -sh "$dir" 2>/dev/null | cut -f1)
            local count=$(find "$dir" -type f 2>/dev/null | wc -l)
            
            echo "<tr><td>$name</td><td>$size</td><td>$count</td></tr>" >> "$report_file"
        fi
    done
    
    cat >> "$report_file" <<-EOF
	    </table>
	</body>
	</html>
	EOF
    
    log "报告已生成: $report_file"
    echo "$report_file"
}

# ==================== 主程序 ====================

COMMAND="${1:-check}"

case "$COMMAND" in
    stats)
        show_stats
        exit 0
        ;;
    report)
        show_stats
        generate_report
        exit 0
        ;;
    set_threshold)
        if [ -n "$2" ]; then
            THRESHOLD_WARNING_MB=$(echo "$2" | sed 's/[MK]//' | awk '{print $1 * ( /M$/? 1 : /K$/? 0.001 : 1 )}')
            log "警告阈值已设置为: $THRESHOLD_WARNING_MB MB"
        else
            echo "用法: $0 set_threshold <值>"
            echo "示例: $0 set_threshold 500M"
        fi
        exit 0
        ;;
    check|"")
        ;;
    help)
        usage
        ;;
    *)
        usage
        ;;
esac

log "========== 备份大小监控 =========="

STATUS=0

check_storage_space || STATUS=1
check_directory_sizes || STATUS=1
check_recent_backup_sizes || STATUS=1

log "========== 监控完成 =========="

exit $STATUS
