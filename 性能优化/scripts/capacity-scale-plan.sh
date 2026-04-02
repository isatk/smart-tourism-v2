#!/bin/bash
#========================================
# 容量规划 - 扩容计划脚本
# 部署路径: /data/performance/scripts/capacity-scale-plan.sh
# 执行频率: 每月1日 07:00
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/capacity-scale-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始制定扩容计划..."

echo "========================================" > ${OUTPUT_FILE}
echo "扩容计划报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 1. 当前资源使用情况
log "1. 采集当前资源使用..."
echo -e "\n【当前资源使用情况】" >> ${OUTPUT_FILE}

# CPU使用率
CPU_USAGE=$(top -bn1 2>/dev/null | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1 || echo "0")
echo "CPU使用率: ${CPU_USAGE}%" >> ${OUTPUT_FILE}

# 内存使用率
MEM_USAGE=$(free -m 2>/dev/null | awk 'NR==2{printf "%.1f", $3*100/$2}' || echo "0")
echo "内存使用率: ${MEM_USAGE}%" >> ${OUTPUT_FILE}

# 磁盘使用率
DISK_USAGE=$(df -h 2>/dev/null | awk 'NR==2{print $5}' | cut -d'%' -f1 || echo "0")
echo "磁盘使用率: ${DISK_USAGE}%" >> ${OUTPUT_FILE}

# 2. 扩容阈值
log "2. 设置扩容阈值..."
echo -e "\n【扩容阈值配置】" >> ${OUTPUT_FILE}
echo "| 资源 | 预警阈值 | 紧急阈值 | 扩容建议 |" >> ${OUTPUT_FILE}
echo "|------|---------|---------|---------|" >> ${OUTPUT_FILE}
echo "| CPU | 70% | 85% | 增加CPU/升级服务器 |" >> ${OUTPUT_FILE}
echo "| 内存 | 75% | 90% | 增加内存/升级服务器 |" >> ${OUTPUT_FILE}
echo "| 磁盘 | 70% | 85% | 扩容磁盘/增加存储 |" >> ${OUTPUT_FILE}
echo "| 带宽 | 60% | 80% | 升级带宽/CDN加速 |" >> ${OUTPUT_FILE}

# 3. 数据库扩容方案
log "3. 制定数据库扩容方案..."
echo -e "\n【数据库扩容方案】" >> ${OUTPUT_FILE}

echo "Phase 1 - 垂直扩容:" >> ${OUTPUT_FILE}
echo "  - 内存: 8GB → 16GB (¥300/月)" >> ${OUTPUT_FILE}
echo "  - 磁盘: 500GB → 1TB SSD (¥200/月)" >> ${OUTPUT_FILE}
echo "  预计支撑: 3000 DAU" >> ${OUTPUT_FILE}

echo "" >> ${OUTPUT_FILE}
echo "Phase 2 - 读写分离:" >> ${OUTPUT_FILE}
echo "  - 添加从库: 2核4G × 1台 (¥300/月)" >> ${OUTPUT_FILE}
echo "  - Redis集群: 16GB × 2台 (¥400/月)" >> ${OUTPUT_FILE}
echo "  预计支撑: 5000 DAU" >> ${OUTPUT_FILE}

echo "" >> ${OUTPUT_FILE}
echo "Phase 3 - 分库分表:" >> ${OUTPUT_FILE}
echo "  - MySQL集群: 3台 (¥1500/月)" >> ${OUTPUT_FILE}
echo "  - Elasticsearch: (¥500/月)" >> ${OUTPUT_FILE}
echo "  预计支撑: 20000+ DAU" >> ${OUTPUT_FILE}

# 4. 带宽扩容方案
log "4. 制定带宽扩容方案..."
echo -e "\n【带宽扩容方案】" >> ${OUTPUT_FILE}

echo "| 阶段 | 带宽 | 适用场景 | 成本 |" >> ${OUTPUT_FILE}
echo "|------|------|---------|------|" >> ${OUTPUT_FILE}
echo "| 当前 | 100Mbps | 0-2000 DAU | 含在服务器 |" >> ${OUTPUT_FILE}
echo "| Phase 2 | 200Mbps | 2000-5000 DAU | +¥300/月 |" >> ${OUTPUT_FILE}
echo "| Phase 3 | 500Mbps | 5000-10000 DAU | +¥800/月 |" >> ${OUTPUT_FILE}
echo "| Phase 4 | CDN加速 | 10000+ DAU | 按量计费 |" >> ${OUTPUT_FILE}

# 5. 成本预算
log "5. 制定成本预算..."
echo -e "\n【成本预算】" >> ${OUTPUT_FILE}

echo "| 阶段 | 时间 | 月成本 | 支撑DAU |" >> ${OUTPUT_FILE}
echo "|------|------|--------|---------|" >> ${OUTPUT_FILE}
echo "| 当前 | 现在 | ¥400 | 2,000 |" >> ${OUTPUT_FILE}
echo "| Phase 1 | +3个月 | ¥700 | 3,000 |" >> ${OUTPUT_FILE}
echo "| Phase 2 | +6个月 | ¥1,200 | 5,000 |" >> ${OUTPUT_FILE}
echo "| Phase 3 | +12个月 | ¥3,500 | 20,000 |" >> ${OUTPUT_FILE}

# 6. 扩容触发条件
log "6. 设置扩容触发条件..."
echo -e "\n【扩容触发条件】" >> ${OUTPUT_FILE}
echo "1. CPU连续3天 > 70%" >> ${OUTPUT_FILE}
echo "2. 内存连续3天 > 75%" >> ${OUTPUT_FILE}
echo "3. 磁盘连续3天 > 70%" >> ${OUTPUT_FILE}
echo "4. 响应时间P95连续3天 > 1000ms" >> ${OUTPUT_FILE}
echo "5. 5xx错误率连续1天 > 3%" >> ${OUTPUT_FILE}

log "扩容计划完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
