#!/bin/bash
# ==========================================
# MySQL 主从复制启动脚本
# 在从库上执行
# ==========================================

set -e
set -o pipefail

MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
MASTER_HOST="192.168.1.5"
MASTER_PORT="3306"
REPL_USER="repl"
REPL_PASS="ReplPass2024!"
LOG_FILE="/var/log/mysql_replication.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}"
}

log "========== 启动主从复制 =========="

# 等待主库就绪
log "等待主库响应..."
for i in {1..30}; do
    if mysql -h${MASTER_HOST} -P${MASTER_PORT} -u${REPL_USER} -p${REPL_PASS} -e "SELECT 1" &>/dev/null; then
        log "主库已就绪"
        break
    fi
    sleep 1
done

# 检查是否已配置
CURRENT_SLAVE=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW SLAVE STATUS\G" 2>/dev/null)

if [ -z "${CURRENT_SLAVE}" ]; then
    log "配置主从复制..."
    mysql -u${MYSQL_USER} -p${MYSQL_PASS} << EOF
STOP SLAVE;
RESET SLAVE ALL;

CHANGE MASTER TO
    MASTER_HOST='${MASTER_HOST}',
    MASTER_PORT=${MASTER_PORT},
    MASTER_USER='${REPL_USER}',
    MASTER_PASSWORD='${REPL_PASS}',
    MASTER_AUTO_POSITION=1,
    GET_MASTER_PUBLIC_KEY=1;

START SLAVE;
EOF
    log "主从复制已启动"
else
    log "主从复制已配置，正在检查状态..."
fi

# 检查复制状态
sleep 2
SLAVE_STATUS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW SLAVE STATUS\G" 2>/dev/null)

IO_THREAD=$(echo "${SLAVE_STATUS}" | grep "Slave_IO_Running:" | awk '{print $2}')
SQL_THREAD=$(echo "${SLAVE_STATUS}" | grep "Slave_SQL_Running:" | awk '{print $2}')
LAG=$(echo "${SLAVE_STATUS}" | grep "Seconds_Behind_Master:" | awk '{print $2}')

log "IO线程: ${IO_THREAD}"
log "SQL线程: ${SQL_THREAD}"
log "复制延迟: ${LAG}秒"

if [ "${IO_THREAD}" == "Yes" ] && [ "${SQL_THREAD}" == "Yes" ]; then
    log "✅ 主从复制运行正常"
else
    log "❌ 主从复制异常，请检查配置"
    log "错误信息: $(echo '${SLAVE_STATUS}' | grep 'Last_Error:' | cut -d: -f2)"
fi
