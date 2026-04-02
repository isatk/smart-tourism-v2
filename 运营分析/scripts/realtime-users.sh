#!/bin/bash
#===========================================================
# 实时用户监控脚本
# 用途: 输出今日实时用户数据
# 执行频率: 每5分钟
#===========================================================

DB_HOST="${DB_HOST:-192.168.1.5}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-analytics_ro}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-weiqing}"

TODAY=$(date '+%Y-%m-%d')
NOW=$(date '+%Y-%m-%d %H:%M:%S')

# 今日活跃用户(DAU)
DAU=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COUNT(DISTINCT user_id)
FROM user_action_log
WHERE DATE(action_time) = CURDATE() AND user_id IS NOT NULL;
" 2>/dev/null || echo "N/A")

# 今日新增用户
NEW_USERS=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COUNT(*)
FROM users
WHERE DATE(created_at) = CURDATE();
" 2>/dev/null || echo "N/A")

# 昨日同期
YEST_DAU=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COUNT(DISTINCT user_id)
FROM user_action_log
WHERE DATE(action_time) = DATE_SUB(CURDATE(), INTERVAL 1 DAY) AND user_id IS NOT NULL;
" 2>/dev/null || echo "0")

DAU_CHG=0
if [[ "$YEST_DAU" =~ ^[0-9]+$ ]] && [[ "$YEST_DAU" -gt 0 ]]; then
  DAU_CHG=$(( (DAU - YEST_DAU) * 100 / YEST_DAU ))
fi

DAU_ARROW="→"
[[ $DAU_CHG -gt 0 ]] && DAU_ARROW="↑" || { [[ $DAU_CHG -lt 0 ]] && DAU_ARROW="↓"; }

# 用户来源分布
SOURCE_DIST=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT COALESCE(source, '未知'), COUNT(*)
FROM users
WHERE DATE(created_at) = CURDATE()
GROUP BY source
ORDER BY COUNT(*) DESC
LIMIT 5;
" 2>/dev/null)

echo "=== 实时用户监控 ==="
echo "时间: $NOW"
echo "今日DAU: $DAU $DAU_ARROW$((DAU_CHG >= 0 ? "+" : ""))$DAU_CHG% (较昨日)"
echo "今日新增: $NEW_USERS 人"

if [[ -n "$SOURCE_DIST" ]]; then
  echo "新增来源分布:"
  echo "$SOURCE_DIST" | sed 's/^/  /'
fi

# JSON
JSON_FILE="${REPORT_BASE_DIR:-/data/analytics/reports/realtime}/users-${TODAY}.json"
mkdir -p "$(dirname "$JSON_FILE")" 2>/dev/null
cat > "$JSON_FILE" <<EOF
{
  "timestamp": "$NOW",
  "section": "realtime_users",
  "data": {
    "dau": $DAU,
    "new_users": $NEW_USERS,
    "dau_change_pct": $DAU_CHG,
    "source_distribution": "$(echo "$SOURCE_DIST" | tr '\n' ',' | sed 's/,$//')"
  }
}
EOF
