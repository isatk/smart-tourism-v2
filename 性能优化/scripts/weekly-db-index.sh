#!/bin/bash
#========================================
# 每周性能巡检 - 索引使用情况分析
# 部署路径: /data/performance/scripts/weekly-db-index.sh
# 执行频率: 每周一 09:30
#========================================

set -e

# 配置
DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="password"
DB_NAME="weiqing"
LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/db-index-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析索引使用情况..."

# 低基数索引（可能无效的索引）
SQL_LOW_CARDINALITY="
SELECT 
    TABLE_NAME,
    INDEX_NAME,
    CARDINALITY,
    SEQ_IN_INDEX
FROM information_schema.statistics
WHERE table_schema = '${DB_NAME}'
  AND CARDINALITY < 100
ORDER BY CARDINALITY ASC;
"

# 高使用频率索引
SQL_HIGH_CARDINALITY="
SELECT 
    TABLE_NAME,
    INDEX_NAME,
    CARDINALITY,
    SEQ_IN_INDEX
FROM information_schema.statistics
WHERE table_schema = '${DB_NAME}'
  AND CARDINALITY > 10000
ORDER BY CARDINALITY DESC
LIMIT 20;
"

echo "========================================" > ${OUTPUT_FILE}
echo "索引分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

echo -e "\n【低基数索引（可能需要删除）】" >> ${OUTPUT_FILE}
mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -N -e "${SQL_LOW_CARDINALITY}" >> ${OUTPUT_FILE}

echo -e "\n【高频索引TOP20】" >> ${OUTPUT_FILE}
mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -N -e "${SQL_HIGH_CARDINALITY}" >> ${OUTPUT_FILE}

# 统计索引总数
TOTAL_INDEX=$(mysql -h${DB_HOST} -P${DB_PORT} -u${DB_USER} -p${DB_PASS} -N -e \
    "SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema='${DB_NAME}';")

log "索引分析完成，共 ${TOTAL_INDEX} 个索引"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
