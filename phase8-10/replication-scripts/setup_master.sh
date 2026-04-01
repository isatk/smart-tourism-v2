#!/bin/bash
# ==========================================
# MySQL 主库配置脚本 - 1主2从架构
# 在主库服务器上执行
# ==========================================

set -e
set -o pipefail

MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
REPL_USER="repl"
REPL_PASS="ReplPass2024!"
LOG_FILE="/var/log/mysql_master_setup.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

mkdir -p /data/log/mysql
touch ${LOG_FILE}

log "========== MySQL 主库配置开始 =========="

# 1. 创建复制专用账号
log "创建复制账号..."
mysql -u${MYSQL_USER} -p${MYSQL_PASS} << 'EOSQL'
CREATE USER IF NOT EXISTS 'repl'@'%' IDENTIFIED BY 'ReplPass2024!';
GRANT REPLICATION SLAVE ON *.* TO 'repl'@'%';
FLUSH PRIVILEGES;
EOSQL

# 2. 配置主库 my.cnf
log "配置主库参数..."
cat >> /etc/mysql/mysql.conf.d/master.cnf << 'EOF'

# ==================== 主从复制配置 ====================
# 服务器唯一ID（主库为1）
server-id = 1

# 启用二进制日志
log_bin = /var/log/mysql/mysql-bin.log
binlog_format = ROW
binlog_row_image = FULL

# 日志保留时间（与增量备份配合）
expire_logs_days = 7

# 最大binlog文件大小
max_binlog_size = 100M

# 需要复制的数据库
binlog_do_db = weiqing

# 不需要复制的数据库（可选）
binlog_ignore_db = mysql
binlog_ignore_db = performance_schema
binlog_ignore_db = information_schema

# 启用GTID复制（推荐）
gtid_mode = ON
enforce_gtid_consistency = ON

# 记录slave更新的内容（启用链式复制时需要）
log_slave_updates = ON

# 同步策略（建议）
sync_binlog = 1
innodb_flush_log_at_trx_commit = 1
EOF

log "主库配置完成，需要重启MySQL服务生效"
log "重启命令: systemctl restart mysql"
