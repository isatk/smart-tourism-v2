#!/bin/bash
#========================================
# 每月深度优化 - 数据库优化脚本
# 部署路径: /data/performance/scripts/monthly-db-optimize.sh
# 执行频率: 每月1日 03:00
#========================================

set -e

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="password"
DB_NAME="weiqing"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/db-optimize-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "${GREEN}开始执行数据库月度优化...${NC}"

echo "========================================" > ${OUTPUT_FILE}
echo "数据库月度优化报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 1. 大表分区检查
log "1. 检查大表分区..."
echo -e "\n【大表分区检查】" >> ${OUTPUT_FILE}

BIG_TABLES=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -N -e "
SELECT table_name, table_rows 
FROM information_schema.tables 
WHERE table_schema='${DB_NAME}' 
  AND table_rows > 1000000
ORDER BY table_rows DESC;" 2>/dev/null)

if [ ! -z "$BIG_TABLES" ]; then
    echo "$BIG_TABLES" >> ${OUTPUT_FILE}
    log "发现大表需要分区"
else
    echo "未发现需要分区的大表" >> ${OUTPUT_FILE}
fi

# 2. 历史数据归档
log "2. 执行历史数据归档..."
echo -e "\n【历史数据归档】" >> ${OUTPUT_FILE}

ARCHIVE_COUNT=0
# 归档3个月前的操作日志（假设有logs表）
ARCHIVE_SQL="
INSERT INTO logs_archive 
SELECT * FROM logs 
WHERE create_time < DATE_SUB(NOW(), INTERVAL 3 MONTH)
  AND NOT EXISTS (SELECT 1 FROM logs_archive WHERE logs.id = logs_archive.id);
"
mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e "$ARCHIVE_SQL" 2>/dev/null
ARCHIVE_COUNT=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e \
    "SELECT ROW_COUNT();" 2>/dev/null | tail -n 1)

echo "已归档记录数: ${ARCHIVE_COUNT}" >> ${OUTPUT_FILE}
log "归档完成，归档 ${ARCHIVE_COUNT} 条记录"

# 3. 删除已归档的原始数据
DELETE_SQL="DELETE FROM logs WHERE create_time < DATE_SUB(NOW(), INTERVAL 3 MONTH) AND id IN (SELECT id FROM logs_archive);"
mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e "$DELETE_SQL" 2>/dev/null

# 4. 碎片整理
log "3. 执行碎片整理..."
echo -e "\n【碎片整理】" >> ${OUTPUT_FILE}

FRAGMENTED_TABLES=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -N -e "
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema='${DB_NAME}' 
  AND data_free > 10 * 1024 * 1024;" 2>/dev/null)

if [ ! -z "$FRAGMENTED_TABLES" ]; then
    echo "$FRAGMENTED_TABLES" | while read table; do
        log "优化表: $table"
        mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e "OPTIMIZE TABLE $table;" 2>/dev/null
        echo "已优化: $table" >> ${OUTPUT_FILE}
    done
else
    echo "无需整理碎片的表" >> ${OUTPUT_FILE}
fi

# 5. 参数调优建议
log "4. 生成参数调优建议..."
echo -e "\n【参数调优建议】" >> ${OUTPUT_FILE}

CURRENT_INNODB_BUFFER=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -e \
    "SHOW VARIABLES LIKE 'innodb_buffer_pool_size';" 2>/dev/null | awk 'NR==2{print $2}')

TOTAL_MEM=$(free -b | awk 'NR==2{print $2}')
SUGGESTED_BUFFER=$(echo "scale=0; $TOTAL_MEM * 70 / 100" | bc)

echo "当前InnoDB缓冲池: ${CURRENT_INNODB_BUFFER}" >> ${OUTPUT_FILE}
echo "建议InnoDB缓冲池: ${SUGGESTED_BUFFER} (70% of total memory)" >> ${OUTPUT_FILE}
echo "建议配置:" >> ${OUTPUT_FILE}
echo "innodb_buffer_pool_size = ${SUGGESTED_BUFFER}" >> ${OUTPUT_FILE}

log "月度优化完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
