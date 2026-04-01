#!/bin/bash
# ==========================================
# MySQL 数据库健康检查脚本
# 综合监控所有关键指标
# ==========================================

set -e
set -o pipefail

# 配置
LOG_DIR="/data/log/mysql"
HEALTH_LOG="${LOG_DIR}/health_check.log"
ALERT_LOG="${LOG_DIR}/health_alert.log"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
ALERT_EMAIL="admin@weiqing.com"  # 告警邮箱

mkdir -p ${LOG_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${HEALTH_LOG}
}

send_alert() {
    SUBJECT="$1"
    BODY="$2"
    log "🚨 告警: ${SUBJECT}"
    # 邮件告警（需要配置邮件服务）
    # echo "${BODY}" | mail -s "${SUBJECT}" ${ALERT_EMAIL} 2>/dev/null
}

log "========== MySQL 健康检查开始 =========="

# 1. MySQL 服务状态
if mysqladmin -u${MYSQL_USER} -p${MYSQL_PASS} ping 2>/dev/null | grep -q "alive"; then
    log "✅ MySQL 服务: 在线"
    MYSQL_STATUS="ONLINE"
else
    log "❌ MySQL 服务: 离线"
    send_alert "MySQL服务离线" "MySQL服务无响应"
    MYSQL_STATUS="OFFLINE"
fi

# 2. 连接数
CONNECTIONS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW STATUS LIKE 'Threads_connected';" 2>/dev/null | grep -v Value | awk '{print $2}')
MAX_CONN=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW VARIABLES LIKE 'max_connections';" 2>/dev/null | grep -v Value | awk '{print $2}')
CONN_PCT=$((CONNECTIONS * 100 / MAX_CONN))
log "✅ 连接数: ${CONNECTIONS}/${MAX_CONN} (${CONN_PCT}%)"
if [ ${CONN_PCT} -gt 80 ]; then
    send_alert "连接数过高" "当前连接数: ${CONNECTIONS}/${MAX_CONN}"
fi

# 3. 查询缓存命中率（MySQL 8.0已移除，仅供参考）
QPS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW GLOBAL STATUS LIKE 'Queries';" 2>/dev/null | grep -v Value | awk '{print $2}')
UPTIME=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW GLOBAL STATUS LIKE 'Uptime';" 2>/dev/null | grep -v Value | awk '{print $2}')
QPS_VAL=$((QPS / UPTIME))
log "✅ QPS: ${QPS_VAL}"

# 4. 缓冲池
POOL_SIZE=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW VARIABLES LIKE 'innodb_buffer_pool_size';" 2>/dev/null | grep -v Value | awk '{print $2}')
POOL_SIZE_MB=$((POOL_SIZE / 1024 / 1024))
POOL_USED=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW ENGINE INNODB STATUS\G" 2>/dev/null | grep "Buffer pool" | awk '{print $3}')
log "✅ 缓冲池大小: ${POOL_SIZE_MB} MB"

# 5. 复制状态
SLAVE_STATUS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW SLAVE STATUS\G" 2>/dev/null)
if [ -n "${SLAVE_STATUS}" ]; then
    IO_RUNNING=$(echo "${SLAVE_STATUS}" | grep "Slave_IO_Running:" | awk '{print $2}')
    SQL_RUNNING=$(echo "${SLAVE_STATUS}" | grep "Slave_SQL_Running:" | awk '{print $2}')
    SECONDS_BEHIND=$(echo "${SLAVE_STATUS}" | grep "Seconds_Behind_Master:" | awk '{print $2}')
    log "✅ 复制状态 - IO: ${IO_RUNNING}, SQL: ${SQL_RUNNING}, 延迟: ${SECONDS_BEHIND}秒"
    
    if [ "${IO_RUNNING}" != "Yes" ] || [ "${SQL_RUNNING}" != "Yes" ]; then
        send_alert "复制中断" "IO: ${IO_RUNNING}, SQL: ${SQL_RUNNING}"
    fi
else
    log "ℹ️  复制状态: 未配置（单服务器）"
fi

# 6. 临时表和文件排序
CREATED_TMP_TABLES=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW GLOBAL STATUS LIKE 'Created_tmp_tables';" 2>/dev/null | grep -v Value | awk '{print $2}')
CREATED_TMP_DISK=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW GLOBAL STATUS LIKE 'Created_tmp_disk_tables';" 2>/dev/null | grep -v Value | awk '{print $2}')
TMP_TABLE_RATIO=$((CREATED_TMP_DISK * 100 / CREATED_TMP_TABLES))
log "✅ 临时表: 磁盘临时表占比 ${TMP_TABLE_RATIO}%"

# 7. 表锁状态
TABLE_LOCKS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW GLOBAL STATUS LIKE 'Table_locks_immediate';" 2>/dev/null | grep -v Value | awk '{print $2}')
log "✅ 表锁立即释放: ${TABLE_LOCKS}"

# 8. 关键指标汇总
log ""
log "========== 关键指标汇总 =========="
log "服务状态:     ${MYSQL_STATUS}"
log "连接使用率:   ${CONN_PCT}%"
log "QPS:          ${QPS_VAL}/秒"
log "缓冲池:       ${POOL_SIZE_MB} MB"
log "临时表磁盘率: ${TMP_TABLE_RATIO}%"
log "复制延迟:     ${SECONDS_BEHIND:-0} 秒"
log "========== 健康检查完成 =========="
