#!/bin/bash
#===========================================================
# 公共函数库
# 包含: 数据库连接、日志输出、JSON构建等通用函数
#===========================================================

# 数据库默认配置
export DB_HOST="${DB_HOST:-192.168.1.5}"
export DB_PORT="${DB_PORT:-3306}"
export DB_USER="${DB_USER:-analytics_ro}"
export DB_PASS="${DB_PASS:-}"
export DB_NAME="${DB_NAME:-weiqing}"
export API_BASE_URL="${API_BASE_URL:-http://192.168.1.5:3000}"
export API_TOKEN="${API_TOKEN:-}"
export REPORT_BASE_DIR="${REPORT_BASE_DIR:-/data/analytics/reports}"
export LOG_DIR="${LOG_DIR:-/data/analytics/logs}"

# 颜色输出
export COLOR_RED='\033[0;31m'
export COLOR_GREEN='\033[0;32m'
export COLOR_YELLOW='\033[0;33m'
export COLOR_BLUE='\033[0;34m'
export COLOR_NC='\033[0m' # No Color

# 日志函数
log_info() {
  echo -e "${COLOR_BLUE}[INFO]${COLOR_NC} $1" | tee -a "${LOG_DIR}/analytics.log" 2>/dev/null
}

log_warn() {
  echo -e "${COLOR_YELLOW}[WARN]${COLOR_NC} $1" | tee -a "${LOG_DIR}/analytics.log" 2>/dev/null
}

log_error() {
  echo -e "${COLOR_RED}[ERROR]${COLOR_NC} $1" | tee -a "${LOG_DIR}/analytics.log" 2>/dev/null
}

log_success() {
  echo -e "${COLOR_GREEN}[OK]${COLOR_NC} $1" | tee -a "${LOG_DIR}/analytics.log" 2>/dev/null
}

# 数据库查询函数
db_query() {
  local sql="$1"
  mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "$sql" 2>/dev/null
}

# 检查数据库连接
db_check() {
  mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -e "SELECT 1" >/dev/null 2>&1
  return $?
}

# 百分比计算（整数）
calc_pct_int() {
  local cur=$1; local prev=$2
  if [[ "$prev" -gt 0 ]]; then
    echo $(( (cur - prev) * 100 / prev ))
  else echo 0; fi
}

# 百分比计算（浮点）
calc_pct_float() {
  local cur=$1; local prev=$2
  echo "scale=1; if($prev=0,0,($cur - $prev) * 100 / $prev)" | bc -l 2>/dev/null
}

# 格式化变化箭头
fmt_arrow() {
  local val=$1
  if [[ $(echo "$val > 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
    echo "↑+$(printf "%.1f" $val)%"
  elif [[ $(echo "$val < 0" | bc -l 2>/dev/null || echo 0) -eq 1 ]]; then
    echo "↓$(printf "%.1f" $val)%"
  else echo "→0%"; fi
}

# JSON数组追加（简单版）
json_array_add() {
  local key=$1; local val=$2; local file=$3
  if [[ -f "$file" ]] && grep -q "\"$key\"" "$file"; then
    # 已存在，更新值
    sed -i "s/\"$key\":[^,]*/\"$key\": $val/" "$file"
  fi
}

# 创建JSON文件
json_init() {
  local file=$1
  mkdir -p "$(dirname "$file")"
  echo "{\"timestamp\":\"$(date '+%Y-%m-%d %H:%M:%S')\",\"section\":\"unknown\",\"data\":{}}" > "$file"
}

# HTTP GET请求
http_get() {
  local url=$1
  if [[ -n "$API_TOKEN" ]]; then
    curl -s -H "Authorization: Bearer $API_TOKEN" "$url" 2>/dev/null
  else
    curl -s "$url" 2>/dev/null
  fi
}

# 数值格式化（千分位）
fmt_num() {
  printf "%',d" "$1" 2>/dev/null || echo "$1"
}

# 金额格式化
fmt_money() {
  printf "¥%'.2f" "$1" 2>/dev/null || echo "¥$1"
}

# 确认提示
confirm() {
  read -p "$1 [y/N]: " ans
  [[ "$ans" =~ ^[Yy]$ ]]
}

# 创建必要的目录
ensure_dirs() {
  mkdir -p "$REPORT_BASE_DIR"/{realtime,trend,user-profile}
  mkdir -p "$LOG_DIR"
  log_info "目录结构已就绪"
}
