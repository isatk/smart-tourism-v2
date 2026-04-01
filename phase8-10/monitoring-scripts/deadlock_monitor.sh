#!/bin/bash
# ==========================================
# MySQL 死锁监控脚本
# ==========================================

set -e
set -o pipefail

# 配置
LOG_DIR="/data/log/mysql"
ALERT_LOG="${LOG_DIR}/deadlock_alert.log"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
DEADLOCK_HISTORY_FILE="${LOG_DIR}/deadlock_history.log"

mkdir -p ${LOG_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${ALERT_LOG}
}

log "========== MySQL 死锁监控 =========="

# 启用死锁信息记录到错误日志
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SET GLOBAL innodb_print_all_deadlocks = ON;" 2>/dev/null
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SET GLOBAL innodb_deadlock_detect = ON;" 2>/dev/null

# 检查最近的死锁
log "最近死锁事件:"
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW ENGINE INNODB STATUS\G" 2>/dev/null | grep -A 20 "LATEST DETECTED DEADLOCK" | while read line; do
    log "  ${line}"
done

# 统计死锁次数
DEADLOCK_COUNT=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW GLOBAL STATUS LIKE 'Innodb_deadlock_detect_count';" 2>/dev/null | grep -v Value | awk '{print $2}')
ROLLBACK_COUNT=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW GLOBAL STATUS LIKE 'Innodb_deduplicated_row_lock_waits';" 2>/dev/null | grep -v Value | awk '{print $2}')

log "死锁检测次数: ${DEADLOCK_COUNT}"
log "回滚操作次数: ${ROLLBACK_COUNT}"

# 分析最近的死锁日志
ERROR_LOG=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW VARIABLES LIKE 'log_error';" 2>/dev/null | grep -v Value | awk '{print $2}')
if [ -n "${ERROR_LOG}" ] && [ -f "${ERROR_LOG}" ]; then
    TODAY=$(date +%Y-%m-%d)
    RECENT_DEADLOCKS=$(grep -c "${TODAY}.*InnoDB.*deadlock" ${ERROR_LOG} 2>/dev/null || echo 0)
    log "今日死锁次数: ${RECENT_DEADLOCKS}"
    
    if [ ${RECENT_DEADLOCKS} -gt 0 ]; then
        log "最近死锁详情:"
        grep "${TODAY}.*InnoDB.*deadlock" ${ERROR_LOG} 2>/dev/null | tail -5 | while read line; do
            log "  ${line}"
        done
        
        # 记录到历史文件
        echo "========== $(date '+%Y-%m-%d %H:%M:%S') ==========" >> ${DEADLOCK_HISTORY_FILE}
        grep "${TODAY}.*InnoDB.*deadlock" ${ERROR_LOG} 2>/dev/null >> ${DEADLOCK_HISTORY_FILE}
    fi
fi

# 建议
log "优化建议:"
log "  1. 检查长时间持有锁的事务"
log "  2. 优化批量操作，减少锁冲突"
log "  3. 考虑调整 innodb_lock_wait_timeout"

log "========== 监控完成 =========="
