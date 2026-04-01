#!/bin/bash
# ==========================================
# MySQL 全量备份脚本 - 每天凌晨2点执行
# 备份目录: /data/backup/mysql/full/
# 保留: 30天
# ==========================================

set -e
set -o pipefail

# 配置
BACKUP_DIR="/data/backup/mysql/full"
DATE=$(date +%Y%m%d_%H%M%S)
LOG_FILE="/var/log/mysql_backup.log"
DB_NAME="weiqing"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
RETENTION_DAYS=30
TIMESTAMP_START=$(date +%s)

# 创建备份目录
mkdir -p ${BACKUP_DIR}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

# 开始备份
log "========== 全量备份开始 =========="
log "备份数据库: ${DB_NAME}"
log "备份路径: ${BACKUP_DIR}"

# 使用 mysqldump 进行全量备份
mysqldump -u${MYSQL_USER} -p${MYSQL_PASS} \
    --single-transaction \
    --routines \
    --triggers \
    --events \
    --master-data=2 \
    --flush-logs \
    --set-gtid-purged=OFF \
    ${DB_NAME} | gzip > ${BACKUP_DIR}/${DB_NAME}_full_${DATE}.sql.gz

# 检查备份是否成功
if [ $? -eq 0 ]; then
    BACKUP_SIZE=$(du -h ${BACKUP_DIR}/${DB_NAME}_full_${DATE}.sql.gz | cut -f1)
    log "备份成功! 文件大小: ${BACKUP_SIZE}"
else
    log "备份失败!"
    exit 1
fi

# 清理过期备份（保留30天）
log "清理超过${RETENTION_DAYS}天的旧备份..."
find ${BACKUP_DIR} -name "${DB_NAME}_full_*.sql.gz" -mtime +${RETENTION_DAYS} -delete
CLEANED_COUNT=$(find ${BACKUP_DIR} -name "${DB_NAME}_full_*.sql.gz" -mtime +${RETENTION_DAYS} 2>/dev/null | wc -l)
log "已清理过期备份文件"

# 记录备份完成时间
TIMESTAMP_END=$(date +%s)
ELAPSED=$((TIMESTAMP_END - TIMESTAMP_START))
log "备份耗时: ${ELAPSED}秒"
log "========== 全量备份完成 =========="
log ""

# 输出备份文件列表
log "当前备份文件列表:"
ls -lh ${BACKUP_DIR} | tail -5
