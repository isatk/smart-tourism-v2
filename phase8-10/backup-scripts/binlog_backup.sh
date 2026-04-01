#!/bin/bash
# ==========================================
# MySQL Binlog 实时备份脚本
# 使用 rsync 实时同步 binlog 到备份目录
# ==========================================

set -e
set -o pipefail

# 配置
SOURCE_BINLOG_DIR="/var/lib/mysql"
BACKUP_DIR="/data/backup/mysql/binlog"
REMOTE_BACKUP=""  # 设置为远程服务器用于异地备份，如: root@192.168.1.100:/data/backup/mysql/binlog
LOG_FILE="/var/log/mysql_binlog_sync.log"
RSYNC_PASSWORD=""  # 设置 rsync 密码（如果使用 rsync daemon）

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

mkdir -p ${BACKUP_DIR}

log "========== Binlog 同步开始 =========="

# 检查 rsync 是否可用
if command -v rsync &> /dev/null; then
    RSYNC_CMD="rsync -avz --progress"
else
    RSYNC_CMD="cp -a"
fi

# 同步 binlog 文件（排除当前正在写入的文件）
for binlog in ${SOURCE_BINLOG_DIR}/mysql-bin.*; do
    if [ -f "${binlog}" ] && [ ! "${binlog}" == "${SOURCE_BINLOG_DIR}/$(ls -t ${SOURCE_BINLOG_DIR}/mysql-bin.* 2>/dev/null | head -1)" ]; then
        ${RSYNC_CMD} ${binlog} ${BACKUP_DIR}/ 2>/dev/null
    fi
done

# 如果配置了远程备份，使用 scp 或 rsync 传输到远程
if [ -n "${REMOTE_BACKUP}" ]; then
    log "同步到远程备份服务器..."
    rsync -avz ${BACKUP_DIR}/ ${REMOTE_BACKUP}/ 2>/dev/null || \
    scp -r ${BACKUP_DIR}/* ${REMOTE_BACKUP}/ 2>/dev/null
fi

# 清理本地超过30天的 binlog 备份
find ${BACKUP_DIR} -name "mysql-bin.*" -mtime +30 -delete 2>/dev/null

log "Binlog 同步完成"
log "========== 完成 =========="
