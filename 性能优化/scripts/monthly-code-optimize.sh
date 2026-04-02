#!/bin/bash
#========================================
# 每月深度优化 - 代码优化脚本
# 部署路径: /data/performance/scripts/monthly-code-optimize.sh
# 执行频率: 每月1日 04:00
#========================================

set -e

LOG_DIR="/data/performance/logs"
OUTPUT_FILE="${LOG_DIR}/code-optimize-$(date +%Y%m%d).log"

log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

mkdir -p ${LOG_DIR}

log "开始执行代码月度优化..."

echo "========================================" > ${OUTPUT_FILE}
echo "代码月度优化报告 $(date '+%Y-%m-%d')" >> ${OUTPUT_FILE}
echo "========================================" >> ${OUTPUT_FILE}

# 1. 热点代码分析（需要接入 APM）
log "1. 分析热点代码..."
echo -e "\n【热点代码识别】" >> ${OUTPUT_FILE}
echo "建议使用 clinic.js / SkyWalking 进行热点分析" >> ${OUTPUT_FILE}
echo "当前 APM 未接入，请先完成 APM 集成" >> ${OUTPUT_FILE}

# 2. N+1 查询检测
log "2. 检测 N+1 查询问题..."
echo -e "\n【N+1 查询检测】" >> ${OUTPUT_FILE}

# 检查代码中的循环查询
if [ -d "/data/app" ]; then
    N_PLUS_ONE=$(grep -rn "for.*query\|for.*SELECT\|forEach.*query" /data/app --include="*.js" 2>/dev/null | head -20)
    if [ ! -z "$N_PLUS_ONE" ]; then
        echo "发现疑似N+1查询:" >> ${OUTPUT_FILE}
        echo "$N_PLUS_ONE" >> ${OUTPUT_FILE}
    else
        echo "未发现明显的N+1查询" >> ${OUTPUT_FILE}
    fi
fi

# 3. 内存泄漏检测
log "3. 检测内存泄漏..."
echo -e "\n【内存泄漏检测】" >> ${OUTPUT_FILE}

# Node.js 内存监控
if command -v node &> /dev/null; then
    NODE_MEM=$(ps aux | grep "node" | grep -v grep | awk '{sum+=$6} END {print sum/1024 "MB"}')
    echo "Node.js 进程内存使用: ${NODE_MEM}" >> ${OUTPUT_FILE}
fi

# 4. 并发优化建议
log "4. 生成并发优化建议..."
echo -e "\n【并发优化建议】" >> ${OUTPUT_FILE}
echo "1. 使用 Promise.all 并行化独立请求" >> ${OUTPUT_FILE}
echo "2. 使用 p-limit 控制并发数" >> ${OUTPUT_FILE}
echo "3. 使用连接池复用数据库连接" >> ${OUTPUT_FILE}

# 5. 代码扫描
log "5. 执行代码质量扫描..."
echo -e "\n【代码扫描结果】" >> ${OUTPUT_FILE}

if [ -d "/data/app" ]; then
    # 检测同步阻塞代码
    SYNC_BLOCK=$(grep -rn "fs.readFileSync\|fs.writeFileSync" /data/app --include="*.js" 2>/dev/null | wc -l)
    echo "同步文件操作次数: ${SYNC_BLOCK}" >> ${OUTPUT_FILE}
    
    # 检测缺少错误处理
    NO_ERROR_HANDLER=$(grep -rn "catch.*(.*)" /data/app --include="*.js" -A2 2>/dev/null | grep -c "throw\|callback(null" || echo 0)
    echo "可能缺少错误处理的catch: ${NO_ERROR_HANDLER}" >> ${OUTPUT_FILE}
fi

log "月度代码优化完成"
log "报告保存到: ${OUTPUT_FILE}"

exit 0
