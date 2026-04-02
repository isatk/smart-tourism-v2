#!/bin/bash
#========================================
# 每周性能巡检 - 前端首屏加载时间
# 部署路径: /data/performance/scripts/weekly-fe-load-time.sh
# 执行频率: 每周一 13:00
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/fe-load-time-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始分析前端加载时间..."

echo "========================================" > ${OUTPUT_FILE}
echo "前端加载时间分析报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 静态资源大小统计
if [ -d "/var/www" ]; then
    echo -e "\n【静态资源大小统计】" >> ${OUTPUT_FILE}
    
    echo "JavaScript文件:" >> ${OUTPUT_FILE}
    find /var/www -name "*.js" -exec ls -lh {} \; 2>/dev/null | awk '{print $5, $9}' | sort -rh | head -10 >> ${OUTPUT_FILE}
    
    echo -e "\nCSS文件:" >> ${OUTPUT_FILE}
    find /var/www -name "*.css" -exec ls -lh {} \; 2>/dev/null | awk '{print $5, $9}' | sort -rh | head -10 >> ${OUTPUT_FILE}
    
    echo -e "\n图片文件(最大10个):" >> ${OUTPUT_FILE}
    find /var/www -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" -o -name "*.gif" 2>/dev/null | \
        xargs ls -lhS 2>/dev/null | head -10 | awk '{print $5, $9}' >> ${OUTPUT_FILE}
fi

# 总体积
TOTAL_SIZE=$(du -sh /var/www 2>/dev/null | cut -f1 || echo "未知")
echo -e "\n静态资源总体积: ${TOTAL_SIZE}" >> ${OUTPUT_FILE}

log "前端加载时间分析完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
