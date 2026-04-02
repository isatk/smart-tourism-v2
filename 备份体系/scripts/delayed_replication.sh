#!/bin/bash
# ============================================================
# 延迟备份脚本
# 功能: 创建延迟1小时的MySQL从库，用于防止误操作
# 执行方式: 后台持续运行 (nohup)
# ============================================================

# ==================== 配置 ====================
BACKUP_ROOT="/data/backup"
LOG_DIR="${BACKUP_ROOT}/logs"

# MySQL主库配置
MASTER_HOST="localhost"
MASTER_PORT="3306"
MASTER_USER="root"
MASTER_PASS="Tourist2024!"

# MySQL从库配置(延迟备份)
SLAVE_HOST="localhost"
SLAVE_PORT="3307"
SLAVE_USER="root"
SLAVE_PASS="Tourist2024!"

# 延迟时间(秒)
DELAY_SECONDS=3600  # 1小时

# 数据目录
SLAVE_DATADIR="/var/lib/mysql-delayed"

# 日志
DELAY_LOG="${LOG_DIR}/delayed_backup_$(date +%Y%m%d).log"
PID_FILE="${BACKUP_ROOT}/scripts/delayed_backup.pid"

# ==================== 函数定义 ====================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$DELAY_LOG"
}

error_exit() {
    log "【错误】$1"
    /data/backup/scripts/backup_alert.sh "延迟备份失败: $1" P1
    exit 1
}

check_mysql_port() {
    local port="$1"
    if timeout 5 bash -c "cat < /dev/null > /dev/tcp/localhost/$port" 2>/dev/null; then
        return 0
    else
        return 1
    fi
}

init_slave() {
    log "初始化延迟从库..."
    
    # 创建延迟从库数据目录
    if [ ! -d "$SLAVE_DATADIR" ]; then
        mkdir -p "$SLAVE_DATADIR"
    fi
    
    # 检查端口是否可用
    if check_mysql_port "$SLAVE_PORT"; then
        log "延迟从库实例已在运行"
        return 0
    fi
    
    # 初始化MySQL实例(使用不同的端口)
    # 注意: 这需要一个完整的MySQL安装和配置
    log "延迟从库端口: $SLAVE_PORT"
    log "延迟时间: ${DELAY_SECONDS}秒 (1小时)"
}

configure_delay() {
    log "配置延迟复制..."
    
    # 连接到延迟从库
    mysql -h "$SLAVE_HOST" \
        -P "$SLAVE_PORT" \
        -u "$SLAVE_USER" \
        -p"$SLAVE_PASS" <<-EOSQL
		STOP SLAVE;
		CHANGE MASTER TO 
		    MASTER_HOST='$MASTER_HOST',
		    MASTER_PORT=$MASTER_PORT,
		    MASTER_USER='$MASTER_USER',
		    MASTER_PASSWORD='$MASTER_PASS',
		    MASTER_CONNECT_RETRY=60,
		    MASTER_DELAY=$DELAY_SECONDS;
		START SLAVE;
	EOSQL
    
    if [ $? -eq 0 ]; then
        log "延迟复制配置成功"
    else
        log "延迟复制配置失败"
    fi
}

check_slave_status() {
    mysql -h "$SLAVE_HOST" \
        -P "$SLAVE_PORT" \
        -u "$SLAVE_USER" \
        -p"$SLAVE_PASS" -e "SHOW SLAVE STATUS\G" 2>/dev/null | grep -E "Slave_IO_Running|Slave_SQL_Running|Seconds_Behind_Master|Delay"
}

get_status() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "运行中 (PID: $PID)"
            return 0
        fi
    fi
    echo "未运行"
    return 1
}

stop_delay() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            log "停止延迟备份进程 (PID: $PID)"
            kill "$PID"
            rm -f "$PID_FILE"
        else
            rm -f "$PID_FILE"
        fi
    fi
    
    # 停止延迟从库
    mysqladmin -h "$SLAVE_HOST" -P "$SLAVE_PORT" -u "$SLAVE_USER" -p"$SLAVE_PASS" shutdown 2>/dev/null || true
    log "延迟从库已停止"
}

recovery_test() {
    log "========== 延迟备份恢复测试 =========="
    log "说明: 延迟备份可恢复1小时前的数据"
    log ""
    log "使用场景:"
    log "  1. 误删除数据后，可从延迟从库立即恢复"
    log "  2. 不需要等待备份，直接查询历史数据"
    log "  3. 作为最后一道数据保护"
    log ""
    log "使用方法:"
    echo "  mysql -h $SLAVE_HOST -P $SLAVE_PORT -u $SLAVE_USER -p'$SLAVE_PASS' weiqing"
}

# ==================== 主程序 ====================

case "$1" in
    start)
        if get_status; then
            echo "延迟备份已在运行"
            exit 1
        fi
        
        log "启动延迟备份..."
        init_slave
        configure_delay
        
        echo $$ > "$PID_FILE"
        
        # 持续监控
        while true; do
            STATUS=$(check_slave_status)
            if [ -n "$STATUS" ]; then
                echo "$STATUS" >> "$DELAY_LOG"
            fi
            sleep 60
        done
        ;;
    stop)
        stop_delay
        log "延迟备份已停止"
        ;;
    status)
        if get_status; then
            log "延迟备份状态:"
            check_slave_status
        else
            echo "延迟备份未运行"
        fi
        ;;
    test)
        recovery_test
        ;;
    *)
        echo "用法: $0 {start|stop|status|test}"
        echo "  start  - 启动延迟备份"
        echo "  stop   - 停止延迟备份"
        echo "  status - 查看延迟备份状态"
        echo "  test   - 查看恢复测试说明"
        echo ""
        echo "注意: 延迟备份会占用额外内存和磁盘空间"
        echo "      延迟时间: 1小时"
        echo "      从库端口: $SLAVE_PORT"
        exit 1
        ;;
esac

exit 0
