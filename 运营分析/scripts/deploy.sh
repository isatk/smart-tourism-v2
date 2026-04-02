#!/bin/bash
#===========================================================
# 部署脚本 - 将分析脚本部署到服务器
# 用法: ./deploy.sh [server_ip]
#===========================================================

SERVER_IP="${1:-192.168.1.5}"
SSH_USER="${SSH_USER:-root}"
SSH_KEY="${SSH_KEY:-~/.ssh/id_rsa}"
LOCAL_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== 智慧旅游分析脚本部署 ==="
echo "目标服务器: $SERVER_IP"
echo "脚本目录: $LOCAL_SCRIPT_DIR"
echo ""

# 检查rsync
if ! command -v rsync &>/dev/null && ! command -v scp &>/dev/null; then
  echo "[错误] 需要 rsync 或 scp 工具"
  exit 1
fi

# 测试SSH连接
echo "[1/4] 测试SSH连接..."
if ssh -i "$SSH_KEY" -o ConnectTimeout=5 -o StrictHostKeyChecking=no "${SSH_USER}@${SERVER_IP}" "echo OK" &>/dev/null; then
  echo "  ✓ SSH连接成功"
else
  echo "  ✗ SSH连接失败，请检查:"
  echo "    - 服务器IP是否正确: $SERVER_IP"
  echo "    - SSH密钥是否配置: $SSH_KEY"
  echo "    - 服务器SSH服务是否运行"
  exit 1
fi

# 在服务器上创建目录结构
echo "[2/4] 创建服务器目录结构..."
ssh -i "$SSH_KEY" "${SSH_USER}@${SERVER_IP}" "
mkdir -p /data/analytics/{scripts/{realtime,trend,user-profile,lib},reports/{realtime,trend,user-profile},logs}
chmod -R 755 /data/analytics
echo '  ✓ 目录创建完成'
" 2>/dev/null

# 传输脚本文件
echo "[3/4] 传输脚本文件..."
cd "$LOCAL_SCRIPT_DIR"
rsync -avz --progress -e "ssh -i $SSH_KEY" \
  --exclude 'deploy.sh' \
  --exclude 'lib/' \
  ./ "${SSH_USER}@${SERVER_IP}:/data/analytics/scripts/" 2>/dev/null || \
scp -r -i "$SSH_KEY" ./*.sh "${SSH_USER}@${SERVER_IP}:/data/analytics/scripts/" 2>/dev/null

# 传输lib
rsync -avz -e "ssh -i $SSH_KEY" \
  ./lib/ "${SSH_USER}@${SERVER_IP}:/data/analytics/scripts/lib/" 2>/dev/null || \
scp -r -i "$SSH_KEY" ./lib "${SSH_USER}@${SERVER_IP}:/data/analytics/scripts/" 2>/dev/null

# 设置执行权限
echo "[4/4] 设置脚本执行权限..."
ssh -i "$SSH_KEY" "${SSH_USER}@${SERVER_IP}" "
  chmod +x /data/analytics/scripts/*.sh
  chmod +x /data/analytics/scripts/realtime/*.sh 2>/dev/null
  chmod +x /data/analytics/scripts/trend/*.sh 2>/dev/null
  chmod +x /data/analytics/scripts/user-profile/*.sh 2>/dev/null
  chmod +x /data/analytics/scripts/lib/*.sh 2>/dev/null
  echo '  ✓ 权限设置完成'
"

echo ""
echo "=== 部署完成 ==="
echo ""
echo "部署清单:"
echo "  脚本目录: /data/analytics/scripts/"
echo "  报告目录: /data/analytics/reports/"
echo "  日志目录: /data/analytics/logs/"
echo ""
echo "下一步操作:"
echo "  1. 配置数据库连接: 编辑 /data/analytics/scripts/lib/common.sh"
echo "  2. 配置定时任务: crontab -e (参考 分析脚本使用手册.md)"
echo "  3. 测试脚本: /data/analytics/scripts/realtime/realtime-orders.sh"
echo ""
echo "手动执行部署命令:"
echo "  rsync -avz -e 'ssh -i $SSH_KEY' ./scripts/ ${SSH_USER}@${SERVER_IP}:/data/analytics/scripts/"
