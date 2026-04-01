#!/bin/bash
# ==========================================
# MySQL 连接数监控脚本
# ==========================================

set -e
set -o pipefail

# 配置
LOG_DIR="/data/log/mysql"
ALERT_LOG="${LOG_DIR}/connection_alert.log"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
MAX_CONNECTIONS=200  # 最大连接数阈值
WARN_CONNECTIONS=150  # 警告阈值（70%）
ALERT_CONNECTIONS=180  # 严重告警阈值（90%）

mkdir -p ${LOG_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${ALERT_LOG}
}

log "========== MySQL 连接数监控 =========="

# 获取当前连接数
CURRENT_CONNECTIONS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW STATUS LIKE 'Threads_connected';" 2>/dev/null | grep -v Value | awk '{print $2}')
MAX_ALLOWED=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW VARIABLES LIKE 'max_connections';" 2>/dev/null | grep -v Value | awk '{print $2}')

log "当前连接数: ${CURRENT_CONNECTIONS}/${MAX_ALLOWED}"

# 计算使用率
USAGE_RATE=$(awk "BEGIN {printf \"%.1f\", (${CURRENT_CONNECTIONS}/${MAX_ALLOWED})*100}")
log "连接使用率: ${USAGE_RATE}%"

# 连接状态分析
RUNNING_THREADS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW STATUS LIKE 'Threads_running';" 2>/dev/null | grep -v Value | awk '{print $2}')
log "当前运行线程: ${RUNNING_THREADS}"

# 最大并发记录
MAX_RUNNING=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW STATUS LIKE 'Threads_running';" 2>/dev/null | grep -v Value | awk '{print $2}')
log "历史最大运行线程: ${MAX_RUNNING}"

# 按用户统计连接
log "按用户连接统计:"
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SELECT user, host, COUNT(*) as count FROM information_schema.processlist GROUP BY user, host ORDER BY count DESC LIMIT 10;" 2>/dev/null | while read line; do
    log "  ${line}"
done

# 告警判断
if [ ${CURRENT_CONNECTIONS} -ge ${ALERT_CONNECTIONS} ]; then
    log "🚨 严重告警: 连接数接近上限 (${CURRENT_CONNECTIONS}/${MAX_ALLOWED})"
    log "建议: 立即检查并优化连接，必要时重启数据库"
elif [ ${CURRENT_CONNECTIONS} -ge ${WARN_CONNECTIONS} ]; then
    log "⚠️  警告: 连接数偏高 (${CURRENT_CONNECTIONS}/${MAX_ALLOWED})"
    log "建议: 监控连接增长，准备扩容"
else
    log "✅ 连接数正常"
fi

# 检查等待中的连接
WAITING_CONNECTIONS=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW STATUS LIKE 'Threads_connected';" 2>/dev/null | grep -v Value | awk '{print $2}')
log "========== 监控完成 =========="
