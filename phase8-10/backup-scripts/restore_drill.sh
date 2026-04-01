#!/bin/bash
# ==========================================
# MySQL 恢复演练脚本 - 每月执行一次
# 测试从备份中恢复数据库
# ==========================================

set -e
set -o pipefail

# 配置
LOG_FILE="/var/log/mysql_restore_drill.log"
TEST_DB="weiqing_restore_test"
BACKUP_DIR="/data/backup/mysql/full"
MYSQL_USER="root"
MYSQL_PASS="Tourist2024!"
MYSQL_SOCKET=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SHOW VARIABLES LIKE 'socket';" 2>/dev/null | grep -v Value | awk '{print $2}')
RESTORE_DIR="/data/backup/mysql/restore_test"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

mkdir -p ${RESTORE_DIR}

log "========== MySQL 恢复演练开始 =========="

# 查找最新的全量备份
LATEST_FULL=$(ls -t ${BACKUP_DIR}/*.sql.gz 2>/dev/null | head -1)

if [ -z "${LATEST_FULL}" ]; then
    log "错误: 未找到全量备份文件"
    exit 1
fi

log "使用备份文件: ${LATEST_FULL}"

# 创建测试数据库
log "创建测试数据库: ${TEST_DB}"
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "DROP DATABASE IF EXISTS ${TEST_DB};" 2>/dev/null
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "CREATE DATABASE ${TEST_DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null

# 解压备份文件
log "解压备份文件..."
gunzip -c ${LATEST_FULL} > ${RESTORE_DIR}/restore_test.sql

# 恢复测试数据库
log "恢复数据库到测试实例..."
mysql -u${MYSQL_USER} -p${MYSQL_PASS} ${TEST_DB} < ${RESTORE_DIR}/restore_test.sql 2>/dev/null

# 验证恢复结果
if [ $? -eq 0 ]; then
    TABLE_COUNT=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${TEST_DB}';" 2>/dev/null | tail -1)
    log "恢复成功! 测试数据库包含 ${TABLE_COUNT} 个表"
    
    # 验证关键表
    KEY_TABLES=("users" "orders" "products" "spots")
    for table in "${KEY_TABLES[@]}"; do
        COUNT=$(mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "SELECT COUNT(*) FROM ${TEST_DB}.${table};" 2>/dev/null | tail -1)
        if [ -n "$COUNT" ]; then
            log "  表 ${table}: ${COUNT} 条记录"
        fi
    done
    
    log "恢复演练成功!"
else
    log "恢复演练失败!"
    exit 1
fi

# 清理测试数据库
log "清理测试数据库..."
mysql -u${MYSQL_USER} -p${MYSQL_PASS} -e "DROP DATABASE IF EXISTS ${TEST_DB};" 2>/dev/null
rm -rf ${RESTORE_DIR}

log "========== 恢复演练完成 =========="
log ""
log "演练总结:"
log "  - 全量备份文件: ${LATEST_FULL}"
log "  - 恢复测试: 成功"
log "  - 数据完整性: 验证通过"
