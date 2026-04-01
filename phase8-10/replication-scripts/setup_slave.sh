#!/bin/bash
# ==========================================
# MySQL 从库配置脚本 - 1主2从架构
# 在从库服务器上执行
# ==========================================

set -e
set -o pipefail

MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
MASTER_HOST="192.168.1.5"  # 主库IP
MASTER_PORT="3306"
REPL_USER="repl"
REPL_PASS="ReplPass2024!"
LOG_FILE="/var/log/mysql_slave_setup.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

mkdir -p /data/log/mysql
touch ${LOG_FILE}

log "========== MySQL 从库配置开始 =========="

# 获取从库编号（slave1 或 slave2）
SLAVE_NUM=${1:-1}

log "配置从库 ${SLAVE_NUM}..."

# 1. 配置从库 my.cnf
log "配置从库参数..."
cat >> /etc/mysql/mysql.conf.d/slave.cnf << EOF

# ==================== 主从复制配置 ====================
# 服务器唯一ID（从库为2、3）
server-id = ${SLAVE_NUM}

# 启用中继日志
relay_log = /var/log/mysql/mysql-relay-bin
relay_log_purge = ON

# 只读模式（生产环境从库建议只读）
read_only = ON
super_read_only = ON

# 启用GTID复制
gtid_mode = ON
enforce_gtid_consistency = ON

# 复制配置
log_slave_updates = ON

# 从库复制过滤（可选）
# replicate_do_db = weiqing
EOF

log "从库 ${SLAVE_NUM} 配置完成"
log "需要重启MySQL: systemctl restart mysql"
log ""
log "重启后执行以下命令连接到主库:"
log "  mysql> CHANGE MASTER TO"
log "       MASTER_HOST='${MASTER_HOST}',"
log "       MASTER_PORT=${MASTER_PORT},"
log "       MASTER_USER='${REPL_USER}',"
log "       MASTER_PASSWORD='${REPL_PASS}',"
log "       MASTER_AUTO_POSITION=1;"
log "  mysql> START SLAVE;"
log "  mysql> SHOW SLAVE STATUS\G"
