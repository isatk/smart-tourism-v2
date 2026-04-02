#!/bin/bash
# requirement-pool.sh
# 需求池管理脚本
# 功能: 需求统计、优先级排序、状态流转
# 数据库: weiqing

set -e

# 配置
DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_NAME="weiqing"
DB_USER="root"
DB_PASS=""

# 输出目录
OUTPUT_DIR="/data/feedback/reports"
DATE=$(date +%Y-%m-%d)
LOG_FILE="${OUTPUT_DIR}/logs/requirement-pool-${DATE}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 操作类型
ACTION=${1:-"status"}

case "$ACTION" in
    "status")
        echo "========================================"
        echo "需求池状态报告 - ${DATE}"
        echo "========================================"
        echo ""
        
        # 整体统计
        echo "【需求池整体统计】"
        execute_sql "
        SELECT 
          COUNT(*) as total,
          SUM(CASE WHEN status='pending' THEN 1 ELSE 0 END) as pending,
          SUM(CASE WHEN status='approved' THEN 1 ELSE 0 END) as approved,
          SUM(CASE WHEN status='in_progress' THEN 1 ELSE 0 END) as in_progress,
          SUM(CASE WHEN status='testing' THEN 1 ELSE 0 END) as testing,
          SUM(CASE WHEN status='done' THEN 1 ELSE 0 END) as done,
          SUM(CASE WHEN status='rejected' THEN 1 ELSE 0 END) as rejected
        FROM requirement_pool;"
        echo ""
        
        # 按优先级统计
        echo "【按优先级分布】"
        execute_sql "
        SELECT 
          priority,
          COUNT(*) as count,
          SUM(CASE WHEN status IN ('approved','in_progress','testing') THEN 1 ELSE 0 END) as active_count
        FROM requirement_pool
        GROUP BY priority
        ORDER BY CASE priority WHEN 'P0' THEN 1 WHEN 'P1' THEN 2 WHEN 'P2' THEN 3 ELSE 4 END;"
        echo ""
        
        # 按来源统计
        echo "【按来源分布】"
        execute_sql "
        SELECT 
          source,
          COUNT(*) as count
        FROM requirement_pool
        GROUP BY source
        ORDER BY count DESC;"
        echo ""
        
        # TOP需求(按优先级+投票)
        echo "【TOP待办需求(优先级排序)】"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 40) as title,
          priority,
          user_count,
          estimated_hours,
          assignee,
          version,
          CASE priority
            WHEN 'P0' THEN 100
            WHEN 'P1' THEN 70
            WHEN 'P2' THEN 40
            WHEN 'P3' THEN 10
          END + user_count * 5 as score
        FROM requirement_pool
        WHERE status IN ('approved', 'in_progress')
        ORDER BY score DESC
        LIMIT 10;"
        echo ""
        ;;
        
    "pending")
        # 待评审需求
        echo "【待评审需求】"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 50) as title,
          source,
          category,
          priority,
          user_count,
          feedback_count,
          created_at
        FROM requirement_pool
        WHERE status = 'pending'
        ORDER BY priority ASC, user_count DESC
        LIMIT 20;"
        ;;
        
    "overdue")
        # 超时未处理
        echo "【超时未处理需求】"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 40) as title,
          status,
          DATEDIFF(NOW(), updated_at) as days_since_update
        FROM requirement_pool
        WHERE status = 'pending'
          AND DATEDIFF(NOW(), updated_at) > 7
        ORDER BY days_since_update DESC;"
        ;;
        
    "add")
        # 添加新需求(参数: title, description, source, category, priority)
        TITLE=${2:-"新需求"}
        DESCRIPTION=${3:-""}
        SOURCE=${4:-"internal"}
        CATEGORY=${5:-"other"}
        PRIORITY=${6:-"P2"}
        
        execute_sql "
        INSERT INTO requirement_pool (title, description, source, category, priority, status)
        VALUES ('$TITLE', '$DESCRIPTION', '$SOURCE', '$CATEGORY', '$PRIORITY', 'pending');"
        
        log "已添加需求: $TITLE"
        ;;
        
    "approve")
        # 审批通过
        REQ_ID=${2:-0}
        VERSION=${3:-""}
        
        if [ "$REQ_ID" -gt 0 ]; then
            execute_sql "UPDATE requirement_pool SET status='approved', version='$VERSION', updated_at=NOW() WHERE id=$REQ_ID;"
            log "已审批通过需求 #$REQ_ID"
        else
            echo "用法: $0 approve <需求ID> [版本号]"
        fi
        ;;
        
    "develop")
        # 开始开发
        REQ_ID=${2:-0}
        ASSIGNEE=${3:-""}
        
        if [ "$REQ_ID" -gt 0 ]; then
            execute_sql "UPDATE requirement_pool SET status='in_progress', assignee='$ASSIGNEE', updated_at=NOW() WHERE id=$REQ_ID;"
            log "已设置需求 #$REQ_ID 为开发中"
        else
            echo "用法: $0 develop <需求ID> [负责人]"
        fi
        ;;
        
    "complete")
        # 完成
        REQ_ID=${2:-0}
        
        if [ "$REQ_ID" -gt 0 ]; then
            execute_sql "UPDATE requirement_pool SET status='done', resolved_at=NOW(), updated_at=NOW() WHERE id=$REQ_ID;"
            log "已标记需求 #$REQ_ID 为完成"
        else
            echo "用法: $0 complete <需求ID>"
        fi
        ;;
        
    "sync")
        # 同步用户投票数
        log "同步需求投票数..."
        
        execute_sql "
        UPDATE requirement_pool r
        SET user_count = (
          SELECT COUNT(DISTINCT user_id) 
          FROM feedback 
          WHERE requirement_id = r.id
        ),
        feedback_count = (
          SELECT COUNT(*) 
          FROM feedback 
          WHERE requirement_id = r.id
        )
        WHERE EXISTS (
          SELECT 1 FROM feedback WHERE requirement_id = r.id
        );"
        
        log "投票数同步完成"
        ;;
        
    *)
        echo "用法: $0 <command> [options]"
        echo ""
        echo "Commands:"
        echo "  status              - 显示需求池状态"
        echo "  pending             - 显示待评审需求"
        echo "  overdue             - 显示超时未处理需求"
        echo "  add <title> [desc] [source] [category] [priority] - 添加新需求"
        echo "  approve <id> [version] - 审批通过"
        echo "  develop <id> [assignee] - 开始开发"
        echo "  complete <id>       - 标记完成"
        echo "  sync                - 同步投票数"
        ;;
esac

log "需求池管理脚本执行完成"
