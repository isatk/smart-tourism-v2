#!/bin/bash
# ==========================================
# MySQL 慢查询监控脚本
# 监控并记录慢查询
# ==========================================

set -e
set -o pipefail

# 配置
LOG_DIR="/data/log/mysql"
SLOW_QUERY_LOG="${LOG_DIR}/slow_query.log"
ALERT_LOG="${LOG_DIR}/slow_query_alert.log"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
SLOW_QUERY_TIME=2  # 慢查询阈值（秒）
ALERT_THRESHOLD=10  # 告警阈值（条/小时）

mkdir -p ${LOG_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${ALERT_LOG}
}

# 确保慢查询日志已启用
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "
    SET GLOBAL slow_query_log = 'ON';
    SET GLOBAL slow_query_log_file = '${SLOW_QUERY_LOG}';
    SET GLOBAL long_query_time = ${SLOW_QUERY_TIME};
    SET GLOBAL log_queries_not_using_indexes = 'ON';
" 2>/dev/null

log "========== 慢查询监控报告 =========="

# 分析慢查询日志
if [ -f "${SLOW_QUERY_LOG}" ]; then
    # 统计慢查询数量
    SLOW_COUNT=$(grep -c "^# Time:" ${SLOW_QUERY_LOG} 2>/dev/null || echo 0)
    log "慢查询总数: ${SLOW_COUNT}"
    
    # 最近1小时的慢查询
    ONE_HOUR_AGO=$(date -d "1 hour ago" +%Y-%m-%d\ %H: 2>/dev/null || date -v-1h +%Y-%m-%d\ %H: 2>/dev/null)
    RECENT_SLOW=$(grep -c "${ONE_HOUR_AGO}" ${SLOW_QUERY_LOG} 2>/dev/null || echo 0)
    log "最近1小时慢查询: ${RECENT_SLOW}"
    
    # 最慢的5条查询
    log "最慢的5条查询:"
    tail -100 ${SLOW_QUERY_LOG} | grep "Query_time:" | sort -k4 -nr | head -5 | while read line; do
        echo "  ${line}" >> ${ALERT_LOG}
    done
    
    # 检查未使用索引的查询
    NO_INDEX_COUNT=$(grep -c "Filesort\|Filescan\|Full_table_scan" ${SLOW_QUERY_LOG} 2>/dev/null || echo 0)
    log "未使用索引查询: ${NO_INDEX_COUNT}"
    
    # 告警判断
    if [ ${RECENT_SLOW} -gt ${ALERT_THRESHOLD} ]; then
        log "⚠️  告警: 慢查询数量超过阈值 (${ALERT_THRESHOLD}/小时)"
        
        # 输出TOP查询
        log "高频慢查询TOP 5:"
        tail -500 ${SLOW_QUERY_LOG} | grep "SELECT\|INSERT\|UPDATE\|DELETE" | sort | uniq -c | sort -nr | head -5 | while read count query; do
            log "  [${count}次] ${query}"
        done
    fi
else
    log "慢查询日志文件不存在"
fi

log "========== 监控完成 =========="
