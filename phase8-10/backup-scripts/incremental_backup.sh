#!/bin/bash
# ==========================================
# MySQL 增量备份脚本 - 每小时执行
# 备份目录: /data/backup/mysql/incremental/
# 基于 binlog 进行增量备份
# ==========================================

set -e
set -o pipefail

# 配置
BACKUP_DIR="/data/backup/mysql/incremental"
LOG_FILE="/var/log/mysql_incr_backup.log"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
BINLOG_DIR=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW VARIABLES LIKE 'log_bin_basename';" 2>/dev/null | grep -v Value | awk '{print $2}' | xargs dirname)
TIMESTAMP_START=$(date +%s)

# 创建备份目录
mkdir -p ${BACKUP_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

# 获取当前的 binlog 位置
get_binlog_position() {
    mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW MASTER STATUS\G" 2>/dev/null | grep -E "File:|Position:" | awk '{print $2}'
}

log "========== 增量备份开始 =========="

# 确保 binlog 目录存在
if [ -z "${BINLOG_DIR}" ] || [ ! -d "${BINLOG_DIR}" ]; then
    log "错误: 无法获取 binlog 目录"
    exit 1
fi

# 创建增量备份点标记
BACKUP_MARKER="${BACKUP_DIR}/backup_marker"
CURRENT_TIME=$(date +%Y%m%d_%H%M%S)

# 如果没有标记文件，创建初始标记（基于全量备份时间）
if [ ! -f ${BACKUP_MARKER} ]; then
    log "首次增量备份，创建初始标记..."
    mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "FLUSH LOGS;" 2>/dev/null
    get_binlog_position > ${BACKUP_MARKER}
    log "初始 binlog 位置: $(cat ${BACKUP_MARKER})"
fi

# 获取上次备份的 binlog 位置
LAST_BINLOG=$(cat ${BACKUP_MARKER})
log "上次备份位置: ${LAST_BINLOG}"

# 刷新日志，创建新的 binlog 文件
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "FLUSH LOGS;" 2>/dev/null

# 获取当前 binlog 位置
CURRENT_BINLOG=$(get_binlog_position)
log "当前 binlog 位置: ${CURRENT_BINLOG}"

# 复制 binlog 文件
cd ${BINLOG_DIR}
BINLOG_FILES=$(ls -t mysql-bin.* 2>/dev/null | head -10)

COPY_COUNT=0
for binlog_file in ${BINLOG_FILES}; do
    # 跳过当前正在使用的 binlog
    if [ "${binlog_file}" == "$(basename ${CURRENT_BINLOG})" ]; then
        continue
    fi
    
    # 检查文件是否在备份点之后
    if ls -t ${binlog_file} 2>/dev/null; then
        cp ${binlog_file} ${BACKUP_DIR}/
        COPY_COUNT=$((COPY_COUNT + 1))
    fi
done

if [ ${COPY_COUNT} -gt 0 ]; then
    log "已复制 ${COPY_COUNT} 个 binlog 文件"
else
    log "没有新的 binlog 文件需要备份"
fi

# 压缩备份文件
find ${BACKUP_DIR} -name "mysql-bin.*" -type f -mmin -60 -exec gzip {} \; 2>/dev/null

# 更新备份标记
echo ${CURRENT_BINLOG} > ${BACKUP_MARKER}

# 清理超过7天的增量备份
find ${BACKUP_DIR} -name "mysql-bin.*.gz" -mtime +7 -delete 2>/dev/null

TIMESTAMP_END=$(date +%s)
ELAPSED=$((TIMESTAMP_END - TIMESTAMP_START))
log "增量备份完成，耗时: ${ELAPSED}秒"
log "========== 增量备份结束 =========="
