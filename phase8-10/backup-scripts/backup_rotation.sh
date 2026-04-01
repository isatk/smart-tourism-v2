#!/bin/bash
# ==========================================
# MySQL 备份保留策略脚本
# 保留: 全量备份30天，增量备份7天，binlog备份30天
# ==========================================

set -e
set -o pipefail

# 配置
LOG_FILE="/var/log/mysql_backup_rotation.log"
FULL_BACKUP_DIR="/data/backup/mysql/full"
INCR_BACKUP_DIR="/data/backup/mysql/incremental"
BINLOG_BACKUP_DIR="/data/backup/mysql/binlog"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

log "========== 备份清理开始 =========="

# 清理全量备份（保留30天）
log "清理全量备份（保留30天）..."
FULL_COUNT_BEFORE=$(find ${FULL_BACKUP_DIR} -name "*.sql.gz" 2>/dev/null | wc -l)
find ${FULL_BACKUP_DIR} -name "*.sql.gz" -mtime +30 -delete 2>/dev/null
FULL_COUNT_AFTER=$(find ${FULL_BACKUP_DIR} -name "*.sql.gz" 2>/dev/null | wc -l)
log "全量备份: 清理前 ${FULL_COUNT_BEFORE} 个，清理后 ${FULL_COUNT_AFTER} 个"

# 清理增量备份（保留7天）
log "清理增量备份（保留7天）..."
INCR_COUNT_BEFORE=$(find ${INCR_BACKUP_DIR} -name "*.gz" 2>/dev/null | wc -l)
find ${INCR_BACKUP_DIR} -name "*.gz" -mtime +7 -delete 2>/dev/null
INCR_COUNT_AFTER=$(find ${INCR_BACKUP_DIR} -name "*.gz" 2>/dev/null | wc -l)
log "增量备份: 清理前 ${INCR_COUNT_BEFORE} 个，清理后 ${INCR_COUNT_AFTER} 个"

# 清理 binlog 备份（保留30天）
log "清理Binlog备份（保留30天）..."
BINLOG_COUNT_BEFORE=$(find ${BINLOG_BACKUP_DIR} -name "mysql-bin.*" 2>/dev/null | wc -l)
find ${BINLOG_BACKUP_DIR} -name "mysql-bin.*" -mtime +30 -delete 2>/dev/null
BINLOG_COUNT_AFTER=$(find ${BINLOG_BACKUP_DIR} -name "mysql-bin.*" 2>/dev/null | wc -l)
log "Binlog备份: 清理前 ${BINLOG_COUNT_BEFORE} 个，清理后 ${BINLOG_COUNT_AFTER} 个"

# 统计总备份大小
TOTAL_SIZE=$(du -sh ${FULL_BACKUP_DIR} ${INCR_BACKUP_DIR} ${BINLOG_BACKUP_DIR} 2>/dev/null | sort -h)
log "当前备份总大小:"
echo "${TOTAL_SIZE}" | while read line; do log "  ${line}"; done

# 清理空的备份目录
find /data/backup/mysql -type d -empty -delete 2>/dev/null

log "========== 备份清理完成 =========="
