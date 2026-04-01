#!/bin/bash
# ==========================================
# MySQL 监控与备份初始化脚本
# 服务器初始化时执行
# ==========================================

set -e
set -o pipefail

LOG_FILE="/var/log/mysql_init.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

log "========== MySQL 监控备份初始化开始 =========="

# 1. 创建目录结构
log "创建目录结构..."
mkdir -p /data/backup/mysql/{full,incremental,binlog}
mkdir -p /data/log/mysql
mkdir -p /data/monitoring/scripts
mkdir -p /data/backup/scripts
log "目录创建完成"

# 2. 配置慢查询日志（MySQL 8.0）
log "配置慢查询日志..."
SLOW_LOG_PATH=$(mysql -uroot -pTourist2024! -N -e "SHOW VARIABLES LIKE 'slow_query_log_file';" 2>/dev/null | awk '{print $2}')
ln -sf ${SLOW_LOG_PATH} /data/log/mysql/slow_query.log
log "慢查询日志软链接: /data/log/mysql/slow_query.log -> ${SLOW_LOG_PATH}"

# 3. 设置脚本执行权限
log "设置脚本执行权限..."
chmod +x /data/backup/scripts/*.sh 2>/dev/null
chmod +x /data/monitoring/scripts/*.sh 2>/dev/null
log "权限设置完成"

# 4. 配置定时任务
log "安装定时任务..."
crontab -l > /tmp/current_crontab 2>/dev/null || true
cat /data/monitoring/crontab_config.txt >> /tmp/current_crontab
crontab /tmp/current_crontab
rm /tmp/current_crontab
log "定时任务安装完成"

# 5. 执行首次全量备份
log "执行首次全量备份..."
bash /data/backup/scripts/full_backup.sh
log "首次备份完成"

log "========== 初始化完成 =========="
log ""
log "后续步骤:"
log "1. 检查 /data/backup/ 目录确认备份文件"
log "2. 检查 /var/log/mysql/ 确认监控日志"
log "3. 验证 crontab: crontab -l"
log "4. 如需安装 Prometheus/Grafana: bash /data/monitoring/scripts/setup_mysqld_exporter.sh"
