#!/bin/bash
# ==========================================
# MySQL 表空间监控脚本
# ==========================================

set -e
set -o pipefail

# 配置
LOG_DIR="/data/log/mysql"
ALERT_LOG="${LOG_DIR}/tablespace_alert.log"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
DISK_WARNING=80  # 磁盘使用率警告（%）
DISK_CRITICAL=90  # 磁盘使用率严重（%）
DB_SIZE_WARNING=5000  # 数据库大小警告（MB）

mkdir -p ${LOG_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${ALERT_LOG}
}

log "========== MySQL 表空间监控 =========="

# 数据库总大小
DB_SIZE=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -N -e "SELECT ROUND(SUM(data_length+index_length)/1024/1024, 2) FROM information_schema.tables WHERE table_schema='weiqing';" 2>/dev/null)
log "数据库总大小: ${DB_SIZE} MB"

# 按表大小排序（前20）
log "占用空间最大的20个表:"
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SELECT table_name, ROUND((data_length+index_length)/1024/1024, 2) as size_mb, table_rows, avg_row_length FROM information_schema.tables WHERE table_schema='weiqing' ORDER BY (data_length+index_length) DESC LIMIT 20;" 2>/dev/null | while read line; do
    log "  ${line}"
done

# 检查磁盘空间
DISK_USAGE=$(df -h / | tail -1 | awk '{print $5}' | sed 's/%//')
DATA_DISK=$(df -h /var/lib/mysql 2>/dev/null | tail -1 | awk '{print $5}' | sed 's/%//' || echo "N/A")
INNODB_SIZE=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW VARIABLES LIKE 'innodb_data_file_path';" 2>/dev/null | grep -v Value | awk '{print $2}')

log "磁盘使用率: ${DISK_USAGE}%"
log "数据盘使用率: ${DATA_DISK}%"

# 表碎片分析
log "表碎片分析（需要OPTIMIZE的表）:"
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SELECT table_name, ROUND(data_free/1024/1024, 2) as free_mb FROM information_schema.tables WHERE table_schema='weiqing' AND data_free > 100 ORDER BY data_free DESC LIMIT 10;" 2>/dev/null | while read line; do
    log "  ${line}"
done

# 告警判断
if [ "${DATA_DISK}" != "N/A" ] && [ ${DATA_DISK} -ge ${DISK_CRITICAL} ]; then
    log "🚨 严重告警: 数据盘使用率超过 ${DISK_CRITICAL}%"
    log "建议: 立即清理数据或扩展磁盘空间"
elif [ "${DATA_DISK}" != "N/A" ] && [ ${DATA_DISK} -ge ${DISK_WARNING} ]; then
    log "⚠️  警告: 数据盘使用率超过 ${DISK_WARNING}%"
    log "建议: 计划清理数据或扩展磁盘"
fi

if [ ${DB_SIZE} -gt ${DB_SIZE_WARNING} ]; then
    log "⚠️  警告: 数据库大小超过 ${DB_SIZE_WARNING} MB"
fi

log "========== 监控完成 =========="
