#!/bin/bash
# ============================================================
# 备份报告脚本
# 功能: 生成备份状态报告
# ============================================================

set -e

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
REPORT_DIR="${BACKUP_ROOT}/reports"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL配置
MYSQL_HOST="localhost"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"

# 日志文件
DATE_FORMAT=$(date +%Y%m%d)
LOG_FILE="${LOG_DIR}/report_${DATE_FORMAT}.log"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

usage() {
    echo "用法: $0 [daily|weekly|monthly]"
    echo ""
    echo "示例:"
    echo "  $0 daily    # 生成日报"
    echo "  $0 weekly   # 生成周报"
    echo "  $0 monthly  # 生成月报"
    exit 1
}

get_backup_stats() {
    local backup_dir="$1"
    local pattern="$2"
    local days="${3:-1}"
    
    if [ -d "$backup_dir" ]; then
        local total=$(find "$backup_dir" -name "$pattern" -mtime -${days} 2>/dev/null | wc -l)
        local size=$(find "$backup_dir" -name "$pattern" -mtime -${days} -exec du -b {} \; 2>/dev/null | awk '{sum+=$1} END {print sum}')
        local size_mb=$((size / 1024 / 1024))
        echo "$total|$size_mb"
    else
        echo "0|0"
    fi
}

count_log_errors() {
    local log_pattern="$1"
    local days="${2:-1}"
    
    if [ -d "$LOG_DIR" ]; then
        find "$LOG_DIR" -name "$log_pattern" -mtime -${days} -exec grep -l "错误\|失败\|error\|fail" {} \; 2>/dev/null | wc -l
    else
        echo "0"
    fi
}

generate_daily_report() {
    local report_file="${REPORT_DIR}/daily_${DATE_FORMAT}.html"
    
    log "生成日报: $report_file"
    
    mkdir -p "$REPORT_DIR"
    
    # 获取统计数据
    local daily_stats=$(get_backup_stats "${BACKUP_ROOT}/full/daily" "*.sql.gz" 1)
    local daily_count=$(echo "$daily_stats" | cut -d'|' -f1)
    local daily_size=$(echo "$daily_stats" | cut -d'|' -f2)
    
    local incr_stats=$(get_backup_stats "${BACKUP_ROOT}/incremental" "*.sql.gz" 1)
    local incr_count=$(echo "$incr_stats" | cut -d'|' -f1)
    local incr_size=$(echo "$incr_stats" | cut -d'|' -f2)
    
    local binlog_count=$(find "${BACKUP_ROOT}/binlog" -name "mysql-bin.*" -mtime -1 2>/dev/null | wc -l)
    
    local error_count=$(count_log_errors "*.log" 1)
    
    # 获取MySQL状态
    local db_size=$(mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" \
        -N -e "SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) FROM information_schema.tables WHERE table_schema='weiqing';" 2>/dev/null || echo "N/A")
    
    local table_count=$(mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$MYSQL_PASS" \
        -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='weiqing';" 2>/dev/null || echo "N/A")
    
    cat > "$report_file" <<-EOF
	<!DOCTYPE html>
	<html>
	<head>
	    <meta charset="UTF-8">
	    <title>备份日报 - ${DATE_FORMAT}</title>
	    <style>
	        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 20px; background: #f5f5f5; }
	        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
	        h1 { color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px; }
	        h2 { color: #555; margin-top: 30px; }
	        table { border-collapse: collapse; width: 100%; margin: 15px 0; }
	        th, td { border: 1px solid #ddd; padding: 12px; text-align: left; }
	        th { background-color: #4CAF50; color: white; }
	        tr:nth-child(even) { background-color: #f9f9f9; }
	        .metric { font-weight: bold; color: #2196F3; }
	        .success { color: #4CAF50; font-weight: bold; }
	        .warning { color: #FF9800; font-weight: bold; }
	        .error { color: #F44336; font-weight: bold; }
	        .summary { background: #E8F5E9; padding: 15px; border-radius: 5px; margin: 20px 0; }
	        .footer { text-align: center; color: #999; margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee; }
	    </style>
	</head>
	<body>
	    <div class="container">
	        <h1>📊 备份日报</h1>
	        <p><strong>报告日期:</strong> ${DATE_FORMAT}</p>
	        <p><strong>生成时间:</strong> $(date '+%Y-%m-%d %H:%M:%S')</p>
	        
	        <div class="summary">
	            <h2>📈 执行摘要</h2>
	            <table>
	                <tr>
	                    <th>指标</th>
	                    <th>数值</th>
	                    <th>状态</th>
	                </tr>
	                <tr>
	                    <td>每日全量备份</td>
	                    <td class="metric">$daily_count 个 (${daily_size} MB)</td>
	                    <td class="\${daily_count}>0?success:error\">\${daily_count}>0?✅ 成功:❌ 失败</td>
	                </tr>
	                <tr>
	                    <td>增量备份</td>
	                    <td class="metric">$incr_count 个 (${incr_size} MB)</td>
	                    <td class="\${incr_count}>0?success:warning\">\${incr_count}>0?✅ 正常:⚠️ 异常</td>
	                </tr>
	                <tr>
	                    <td>Binlog备份</td>
	                    <td class="metric">$binlog_count 个</td>
	                    <td class="success">✅ 正常</td>
	                </tr>
	                <tr>
	                    <td>错误/告警</td>
	                    <td class="metric">$error_count</td>
	                    <td class="\${error_count}>0?warning:success\">\${error_count}>0?⚠️ 有问题:✅ 无异常</td>
	                </tr>
	            </table>
	        </div>
	        
	        <h2>🗄️ 数据库信息</h2>
	        <table>
	            <tr>
	                <th>项目</th>
	                <th>数值</th>
	            </tr>
	            <tr>
	                <td>数据库大小</td>
	                <td class="metric">${db_size} MB</td>
	            </tr>
	            <tr>
	                <td>数据表数量</td>
	                <td class="metric">$table_count</td>
	            </tr>
	        </table>
	        
	        <h2>📁 备份存储</h2>
	        <table>
	            <tr>
	                <th>备份类型</th>
	                <th>保留数量</th>
	                <th>总大小</th>
	            </tr>
	            <tr>
	                <td>每日全量</td>
	                <td>$(find "${BACKUP_ROOT}/full/daily" -name "*.sql.gz" 2>/dev/null | wc -l)</td>
	                <td>$(du -sh "${BACKUP_ROOT}/full/daily" 2>/dev/null | cut -f1 || echo "-")</td>
	            </tr>
	            <tr>
	                <td>每周全量</td>
	                <td>$(find "${BACKUP_ROOT}/full/weekly" -name "*.sql.gz" 2>/dev/null | wc -l)</td>
	                <td>$(du -sh "${BACKUP_ROOT}/full/weekly" 2>/dev/null | cut -f1 || echo "-")</td>
	            </tr>
	            <tr>
	                <td>XtraBackup</td>
	                <td>$(find "${BACKUP_ROOT}/full/xtrabackup" -type d -name "xtrabackup_*" 2>/dev/null | wc -l)</td>
	                <td>$(du -sh "${BACKUP_ROOT}/full/xtrabackup" 2>/dev/null | cut -f1 || echo "-")</td>
	            </tr>
	            <tr>
	                <td>增量备份</td>
	                <td>$(find "${BACKUP_ROOT}/incremental" -name "*.sql.gz" 2>/dev/null | wc -l)</td>
	                <td>$(du -sh "${BACKUP_ROOT}/incremental" 2>/dev/null | cut -f1 || echo "-")</td>
	            </tr>
	            <tr>
	                <td>Binlog</td>
	                <td>$(find "${BACKUP_ROOT}/binlog" -name "mysql-bin.*" 2>/dev/null | wc -l)</td>
	                <td>$(du -sh "${BACKUP_ROOT}/binlog" 2>/dev/null | cut -f1 || echo "-")</td>
	            </tr>
	        </table>
	        
	        <h2>💾 存储空间</h2>
	        <p>备份总大小: <span class="metric">$(du -sh "${BACKUP_ROOT}" 2>/dev/null | cut -f1 || echo "-")</span></p>
	        <p>磁盘使用率: <span class="metric">$(df -h "${BACKUP_ROOT}" | awk 'NR==2 {print $5}')</span></p>
	        <p>可用空间: <span class="metric">$(df -h "${BACKUP_ROOT}" | awk 'NR==2 {print $4}')</span></p>
	        
	        <div class="footer">
	            <p>智慧旅游综合服务平台 - 备份日报</p>
	            <p>如有疑问请联系系统管理员</p>
	        </div>
	    </div>
	</body>
	</html>
	EOF
    
    log "日报生成完成: $report_file"
    echo "$report_file"
}

generate_weekly_report() {
    local report_file="${REPORT_DIR}/weekly_$(date +%Y_%V).html"
    
    log "生成周报: $report_file"
    
    mkdir -p "$REPORT_DIR"
    
    # 获取周统计数据
    local daily_count=$(find "${BACKUP_ROOT}/full/daily" -name "*.sql.gz" -mtime -7 2>/dev/null | wc -l)
    local incr_count=$(find "${BACKUP_ROOT}/incremental" -name "*.sql.gz" -mtime -7 2>/dev/null | wc -l)
    local error_count=$(count_log_errors "*.log" 7)
    
    cat > "$report_file" <<-EOF
	<!DOCTYPE html>
	<html>
	<head>
	    <meta charset="UTF-8">
	    <title>备份周报 - $(date +%Y年第%V周)</title>
	    <style>
	        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 20px; background: #f5f5f5; }
	        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; }
	        h1 { color: #333; }
	        .metric { font-size: 24px; color: #2196F3; font-weight: bold; }
	    </style>
	</head>
	<body>
	    <div class="container">
	        <h1>📊 备份周报</h1>
	        <p>报告周期: $(date -d "7 days ago" +%Y-%m-%d) ~ $(date +%Y-%m-%d)</p>
	        <p>生成时间: $(date '+%Y-%m-%d %H:%M:%S')</p>
	        
	        <h2>本周统计</h2>
	        <p>每日全量备份: <span class="metric">$daily_count</span> 个</p>
	        <p>增量备份: <span class="metric">$incr_count</span> 个</p>
	        <p>错误/告警: <span class="metric">$error_count</span> 个</p>
	        
	        <h2>备份成功率</h2>
	        <p>本周备份成功率: <span class="metric">$(echo "scale=2; ($daily_count * 100) / 7" | bc 2>/dev/null || echo "100")%</span></p>
	    </div>
	</body>
	</html>
	EOF
    
    log "周报生成完成: $report_file"
    echo "$report_file"
}

generate_monthly_report() {
    local report_file="${REPORT_DIR}/monthly_$(date +%Y_%m).html"
    
    log "生成月报: $report_file"
    
    mkdir -p "$REPORT_DIR"
    
    cat > "$report_file" <<-EOF
	<!DOCTYPE html>
	<html>
	<head>
	    <meta charset="UTF-8">
	    <title>备份月报 - $(date +%Y年%m月)</title>
	</head>
	<body>
	    <h1>📊 备份月报</h1>
	    <p>报告月份: $(date +%Y年%m月)</p>
	</body>
	</html>
	EOF
    
    log "月报生成完成: $report_file"
    echo "$report_file"
}

# ==================== 主程序 ====================

REPORT_TYPE="${1:-daily}"

log "========== 开始生成备份报告 =========="
log "报告类型: $REPORT_TYPE"

case "$REPORT_TYPE" in
    daily)
        generate_daily_report
        ;;
    weekly)
        generate_weekly_report
        ;;
    monthly)
        generate_monthly_report
        ;;
    *)
        usage
        ;;
esac

log "========== 报告生成完成 =========="

exit 0
