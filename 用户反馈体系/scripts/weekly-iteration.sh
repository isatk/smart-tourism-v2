#!/bin/bash
# weekly-iteration.sh
# 每周迭代管理脚本
# 功能: Sprint计划、任务分配、进度追踪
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
YEAR=$(date +%Y)
WEEK=$(date +%V)
LOG_FILE="${OUTPUT_DIR}/logs/weekly-iteration-${YEAR}-W${WEEK}.log"

# 创建日志目录
mkdir -p "${OUTPUT_DIR}/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

execute_sql() {
    mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" ${DB_PASS:+-p"$DB_PASS"} "$DB_NAME" -e "$1" 2>/dev/null
}

# 操作类型
ACTION=${1:-"report"}

log "开始执行每周迭代管理..."

case "$ACTION" in
    "report")
        # 周报
        REPORT_FILE="${OUTPUT_DIR}/sprint-report-${YEAR}-W${WEEK}.txt"
        
        echo "========================================" > "$REPORT_FILE"
        echo "Sprint周报 - ${YEAR}年第${WEEK}周" >> "$REPORT_FILE"
        echo "日期范围: $(date -d 'monday this week' +%Y.%m.%d) - $(date -d 'sunday this week' +%Y.%m.%d)" >> "$REPORT_FILE"
        echo "========================================" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        # 本周新增需求
        echo "【本周新增需求】" >> "$REPORT_FILE"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 40) as title,
          priority,
          source,
          assignee,
          created_at
        FROM requirement_pool
        WHERE YEARWEEK(created_at, 1) = YEARWEEK(CURRENT_DATE, 1)
        ORDER BY created_at DESC
        LIMIT 10;" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        # 本周完成需求
        echo "【本周完成需求】" >> "$REPORT_FILE"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 40) as title,
          priority,
          resolved_at,
          actual_hours
        FROM requirement_pool
        WHERE status = 'done'
          AND YEARWEEK(resolved_at, 1) = YEARWEEK(CURRENT_DATE, 1)
        ORDER BY resolved_at DESC;" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        # 进行中的需求
        echo "【进行中的需求】" >> "$REPORT_FILE"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 40) as title,
          priority,
          status,
          assignee,
          estimated_hours,
          DATEDIFF(target_date, CURRENT_DATE) as days_to_deadline
        FROM requirement_pool
        WHERE status IN ('approved', 'in_progress', 'testing')
        ORDER BY priority ASC, days_to_deadline ASC
        LIMIT 15;" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        # Sprint统计
        echo "【Sprint统计】" >> "$REPORT_FILE"
        execute_sql "
        SELECT 
          COUNT(*) as total,
          SUM(CASE WHEN status='in_progress' THEN 1 ELSE 0 END) as in_progress,
          SUM(CASE WHEN status='testing' THEN 1 ELSE 0 END) as testing,
          SUM(CASE WHEN status='done' THEN 1 ELSE 0 END) as done,
          SUM(estimated_hours) as total_hours,
          SUM(actual_hours) as actual_hours
        FROM requirement_pool
        WHERE YEARWEEK(COALESCE(resolved_at, NOW()), 1) = YEARWEEK(CURRENT_DATE, 1)
           OR status IN ('approved', 'in_progress', 'testing');" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        # 延期风险
        echo "【延期风险需求】" >> "$REPORT_FILE"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 40) as title,
          priority,
          target_date,
          DATEDIFF(target_date, CURRENT_DATE) as days_left
        FROM requirement_pool
        WHERE status IN ('in_progress', 'testing')
          AND target_date < DATE_ADD(CURRENT_DATE, INTERVAL 3 DAY)
        ORDER BY target_date ASC;" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        # 本周反馈处理情况
        echo "【本周反馈处理情况】" >> "$REPORT_FILE"
        execute_sql "
        SELECT 
          COUNT(*) as total_feedback,
          SUM(CASE WHEN status='resolved' THEN 1 ELSE 0 END) as resolved,
          SUM(CASE WHEN status IN ('pending','processing') THEN 1 ELSE 0 END) as pending,
          ROUND(SUM(CASE WHEN status='resolved' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as resolution_rate
        FROM feedback
        WHERE YEARWEEK(created_at, 1) = YEARWEEK(CURRENT_DATE, 1);" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        # 本周满意度
        echo "【本周满意度】" >> "$REPORT_FILE"
        execute_sql "
        SELECT 
          COUNT(*) as responses,
          ROUND(AVG(score), 2) as avg_satisfaction,
          ROUND((SUM(CASE WHEN score >= 9 THEN 1 ELSE 0 END) - 
                 SUM(CASE WHEN score < 7 THEN 1 ELSE 0 END)) * 100.0 / 
                 COUNT(*), 0) as nps_score
        FROM feedback_satisfaction
        WHERE YEARWEEK(created_at, 1) = YEARWEEK(CURRENT_DATE, 1)
          AND score IS NOT NULL;" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        
        echo "报告生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$REPORT_FILE"
        
        cat "$REPORT_FILE"
        log "Sprint周报已保存"
        ;;
        
    "planning")
        # Sprint规划 - 显示待排期需求
        echo "【待排期需求(TOP优先级)】"
        execute_sql "
        SELECT 
          id,
          LEFT(title, 50) as title,
          priority,
          user_count,
          estimated_hours,
          category,
          CASE priority
            WHEN 'P0' THEN 100
            WHEN 'P1' THEN 70
            WHEN 'P2' THEN 40
            WHEN 'P3' THEN 10
          END + user_count * 5 as score
        FROM requirement_pool
        WHERE status = 'approved'
        ORDER BY score DESC
        LIMIT 20;"
        ;;
        
    "sprint")
        # 创建新Sprint
        SPRINT_NAME="${2:-Sprint-${WEEK}}"
        
        echo "创建Sprint: ${SPRINT_NAME}"
        echo "请从待排期需求中选择需求ID添加到Sprint"
        ;;
        
    "burndown")
        # 燃尽图数据
        echo "【燃尽图数据】"
        execute_sql "
        SELECT 
          DATE(created_at) as date,
          COUNT(*) as remaining
        FROM requirement_pool
        WHERE status NOT IN ('done', 'rejected')
          AND created_at >= DATE_SUB(CURRENT_DATE, INTERVAL 14 DAY)
        GROUP BY DATE(created_at)
        ORDER BY date;"
        ;;
        
    "review")
        # Sprint回顾 - 计算完成率
        echo "【Sprint回顾】"
        execute_sql "
        SELECT 
          COUNT(*) as planned,
          SUM(CASE WHEN status='done' THEN 1 ELSE 0 END) as completed,
          SUM(CASE WHEN status IN ('in_progress','testing') THEN 1 ELSE 0 END) as carry_over,
          ROUND(SUM(CASE WHEN status='done' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) as completion_rate
        FROM requirement_pool
        WHERE YEARWEEK(COALESCE(updated_at, created_at), 1) = YEARWEEK(DATE_SUB(CURRENT_DATE, INTERVAL 1 WEEK), 1);"
        ;;
        
    *)
        echo "用法: $0 <command> [options]"
        echo ""
        echo "Commands:"
        echo "  report              - Sprint周报"
        echo "  planning            - Sprint规划(待排期需求)"
        echo "  sprint [name]       - 创建新Sprint"
        echo "  burndown            - 燃尽图数据"
        echo "  review              - Sprint回顾"
        ;;
esac

log "每周迭代管理脚本执行完成"
