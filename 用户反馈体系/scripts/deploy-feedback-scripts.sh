#!/bin/bash
# deploy-feedback-scripts.sh
# 部署反馈体系脚本到服务器
# 使用方式: bash deploy-feedback-scripts.sh

set -e

# 配置服务器信息
SERVER_IP="192.168.1.5"
SERVER_USER="root"  # 根据实际情况修改
SSH_KEY="$USERPROFILE/.ssh/id_ed25519"  # 根据实际情况修改

# 本地脚本目录
LOCAL_DIR="C:/Users/Administrator/tourist-admin/用户反馈体系/scripts"
REMOTE_DIR="/data/feedback/scripts"
REMOTE_REPORTS_DIR="/data/feedback/reports"

echo "========================================"
echo "反馈体系脚本部署"
echo "目标服务器: ${SERVER_IP}"
echo "========================================"

# 检查本地文件
echo ""
echo "1. 检查本地文件..."
if [ ! -d "$LOCAL_DIR" ]; then
    echo "错误: 本地目录不存在: $LOCAL_DIR"
    exit 1
fi

echo "本地文件列表:"
ls -la "$LOCAL_DIR"

# 部署脚本
echo ""
echo "2. 创建远程目录..."
ssh -i "$SSH_KEY" "${SERVER_USER}@${SERVER_IP}" "mkdir -p ${REMOTE_DIR} ${REMOTE_REPORTS_DIR}/logs"

echo ""
echo "3. 上传脚本文件..."
for script in feedback-trend-daily.sh feedback-trend-weekly.sh feedback-hot-topics.sh \
             satisfaction-trend.sh nps-analysis.sh requirement-pool.sh \
             improvement-comparison.sh weekly-iteration.sh; do
    echo "上传: $script"
    scp -i "$SSH_KEY" "$LOCAL_DIR/$script" "${SERVER_USER}@${SERVER_IP}:${REMOTE_DIR}/"
done

# 上传数据库脚本
echo ""
echo "4. 上传数据库脚本..."
scp -i "$SSH_KEY" "$LOCAL_DIR/database-schema.sql" "${SERVER_USER}@${SERVER_IP}:${REMOTE_DIR}/"

# 设置执行权限
echo ""
echo "5. 设置脚本执行权限..."
ssh -i "$SSH_KEY" "${SERVER_USER}@${SERVER_IP}" "chmod +x ${REMOTE_DIR}/*.sh"

# 验证部署
echo ""
echo "6. 验证部署..."
ssh -i "$SSH_KEY" "${SERVER_USER}@${SERVER_IP}" "ls -la ${REMOTE_DIR}/"

echo ""
echo "========================================"
echo "部署完成!"
echo "========================================"
echo ""
echo "后续步骤:"
echo "1. 在服务器上执行数据库脚本:"
echo "   mysql -u root -p weiqing < ${REMOTE_DIR}/database-schema.sql"
echo ""
echo "2. 添加定时任务 (crontab):"
echo "   0 8 * * * ${REMOTE_DIR}/feedback-trend-daily.sh"
echo "   0 9 * * 1 ${REMOTE_DIR}/feedback-trend-weekly.sh"
echo "   0 9 * * * ${REMOTE_DIR}/feedback-hot-topics.sh"
echo "   0 8 * * * ${REMOTE_DIR}/satisfaction-trend.sh"
echo "   0 9 * * * ${REMOTE_DIR}/nps-analysis.sh"
