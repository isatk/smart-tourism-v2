#!/bin/bash
#========================================
# 每周性能巡检 - 资源大小优化分析
# 部署路径: /data/performance/scripts/weekly-fe-resource.sh
# 执行频率: 每周一 13:30
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/fe-resource-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析前端资源..."

echo "========================================" > ${OUTPUT_FILE}
echo "前端资源优化分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

if [ -d "/var/www" ]; then
    # 大文件告警 (>1MB)
    echo -e "\n【大于1MB的文件（需优化）】" >> ${OUTPUT_FILE}
    find /var/www -type f -size +1M 2>/dev/null | while read f; do
        SIZE=$(ls -lh "$f" | awk '{print $5}')
        echo "${SIZE} $f" >> ${OUTPUT_FILE}
    done
    
    # 图片压缩建议
    echo -e "\n【图片压缩建议】" >> ${OUTPUT_FILE}
    find /var/www -name "*.jpg" -o -name "*.jpeg" 2>/dev/null | while read f; do
        SIZE=$(stat -c%s "$f" 2>/dev/null || echo 0)
        if [ "$SIZE" -gt 200000 ]; then
            echo "建议压缩: $f ($(echo "scale=2; $SIZE/1024" | bc)KB)" >> ${OUTPUT_FILE}
        fi
    done
fi

log "资源优化分析完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
