#!/bin/bash
#===========================================================
# 实时在线人数监控脚本
# 用途: 输出当前实时在线人数
# 执行频率: 每1分钟
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

NOW=$(date '+%Y-%m-%d %H:%M:%S')

# 方法1: 通过WebSocket/在线表查询
ONLINE_COUNT=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COUNT(*)
FROM online_users
WHERE last_active > DATE_SUB(NOW(), INTERVAL 5 MINUTE);
" 2>/dev/null || echo "N/A")

# 方法2: 通过用户操作日志推算(最近5分钟有操作的用户)
ALT_COUNT=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COUNT(DISTINCT user_id)
FROM user_action_log
WHERE action_time > DATE_SUB(NOW(), INTERVAL 5 MINUTE) AND user_id IS NOT NULL;
" 2>/dev/null || echo "N/A")

# 最近1小时在线峰值
PEAK=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COALESCE(MAX(cnt), 0)
FROM (
  SELECT COUNT(DISTINCT user_id) as cnt
  FROM user_action_log
  WHERE action_time >= DATE_SUB(NOW(), INTERVAL 1 HOUR)
    AND user_id IS NOT NULL
  GROUP BY FLOOR(UNIX_TIMESTAMP(action_time) / 300)
) t;
" 2>/dev/null || echo "N/A")

echo "=== 实时在线人数 ==="
echo "时间: $NOW"
echo "当前在线(5min): $ONLINE_COUNT 人"
echo "当前活跃(5min): $ALT_COUNT 人"
echo "过去1小时峰值: $PEAK 人"

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/realtime}/online.json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
cat > "$JSON_FILE" <<EOF
{
  "timestamp": "$NOW",
  "section": "realtime_online",
  "data": {
    "online_count": $ONLINE_COUNT,
    "active_count_5min": $ALT_COUNT,
    "peak_1hour": $PEAK
  }
}
EOF
