#!/bin/bash
# ==========================================
# MySQL 主从延迟监控脚本
# ==========================================

set -e
set -o pipefail

LOG_DIR="/data/log/mysql"
ALERT_LOG="${LOG_DIR}/replication_alert.log"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
ALERT_THRESHOLD=30  # 延迟告警阈值（秒）
CRITICAL_THRESHOLD=300  # 严重告警（5分钟）

mkdir -p ${LOG_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${ALERT_LOG}"
}

log "========== 主从延迟监控 =========="

SLAVE_STATUS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW SLAVE STATUS\G" 2>/dev/null)

if [ -z "${SLAVE_STATUS}" ]; then
    log "未检测到从库配置（单服务器模式）"
    exit 0
fi

IO_THREAD=$(echo "${SLAVE_STATUS}" | grep "Slave_IO_Running:" | awk '{print $2}')
SQL_THREAD=$(echo "${SLAVE_STATUS}" | grep "Slave_SQL_Running:" | awk '{print $2}')
LAG=$(echo "${SLAVE_STATUS}" | grep "Seconds_Behind_Master:" | awk '{print $2}')
MASTER_LOG=$(echo "${SLAVE_STATUS}" | grep "Master_Log_File:" | awk '{print $2}')
RELAY_LOG=$(echo "${SLAVE_STATUS}" | grep "Relay_Log_File:" | awk '{print $2}')

log "IO线程状态: ${IO_THREAD}"
log "SQL线程状态: ${SQL_THREAD}"
log "当前延迟: ${LAG}秒"
log "主库日志: ${MASTER_LOG}"

# 检查线程状态
if [ "${IO_THREAD}" != "Yes" ]; then
    log "🚨 严重: IO线程未运行"
    LAST_ERROR=$(echo "${SLAVE_STATUS}" | grep "Last_IO_Error:" | cut -d: -f2-)
    log "IO错误: ${LAST_ERROR}"
fi

if [ "${SQL_THREAD}" != "Yes" ]; then
    log "🚨 严重: SQL线程未运行"
    LAST_ERROR=$(echo "${SLAVE_STATUS}" | grep "Last_SQL_Error:" | cut -d: -f2-)
    log "SQL错误: ${LAST_ERROR}"
fi

# 延迟告警
if [ "${LAG}" != "NULL" ] && [ ${LAG} -gt 0 ]; then
    if [ ${LAG} -gt ${CRITICAL_THRESHOLD} ]; then
        log "🚨 严重: 复制延迟超过 ${CRITICAL_THRESHOLD} 秒"
    elif [ ${LAG} -gt ${ALERT_THRESHOLD} ]; then
        log "⚠️  警告: 复制延迟 ${LAG} 秒"
    fi
fi

# 检查错误计数
IO_ERRNO=$(echo "${SLAVE_STATUS}" | grep "Last_IO_Errno:" | awk '{print $2}')
SQL_ERRNO=$(echo "${SLAVE_STATUS}" | grep "Last_SQL_Errno:" | awk '{print $2}')

if [ "${IO_ERRNO}" != "0" ]; then
    log "IO错误码: ${IO_ERRNO}"
fi

if [ "${SQL_ERRNO}" != "0" ]; then
    log "SQL错误码: ${SQL_ERRNO}"
fi

log "========== 监控完成 =========="
