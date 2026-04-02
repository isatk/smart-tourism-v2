#!/bin/bash
# =====================================================
# 运营分析脚本部署脚本
# 部署路径: 192.168.1.5:/data/analytics/
# =====================================================

SERVER="192.168.1.5"
USER="root"
REMOTE_PATH="/data/analytics"
LOCAL_PATH="C:/Users/Administrator/tourist-admin/scripts/analytics"

echo "=============================================="
echo "运营分析脚本部署"
echo "目标服务器: $SERVER"
echo "目标路径: $REMOTE_PATH"
echo "=============================================="

# 创建远程目录
echo ""
echo "[1/4] 创建远程目录..."
ssh $USER@$SERVER "mkdir -p $REMOTE_PATH/scripts $REMOTE_PATH/output $REMOTE_PATH/ab-test/configs $REMOTE_PATH/ab-test/results"

# 上传分析脚本
echo ""
echo "[2/4] 上传分析脚本..."
scp $LOCAL_PATH/product-*.sh $USER@$SERVER:$REMOTE_PATH/scripts/
scp $LOCAL_PATH/order-*.sh $USER@$SERVER:$REMOTE_PATH/scripts/
scp $LOCAL_PATH/coupon-*.sh $USER@$SERVER:$REMOTE_PATH/scripts/
scp $LOCAL_PATH/campaign-*.sh $USER@$SERVER:$REMOTE_PATH/scripts/
scp $LOCAL_PATH/user-*.sh $USER@$SERVER:$REMOTE_PATH/scripts/
scp $LOCAL_PATH/roi-*.sh $USER@$SERVER:$REMOTE_PATH/scripts/

# 上传A/B测试配置
echo ""
echo "[3/4] 上传A/B测试配置..."
scp $LOCAL_PATH/ab-test-*.json $USER@$SERVER:$REMOTE_PATH/ab-test/configs/

# 设置执行权限
echo ""
echo "[4/4] 设置执行权限..."
ssh $USER@$SERVER "chmod +x $REMOTE_PATH/scripts/*.sh"

echo ""
echo "=============================================="
echo "部署完成！"
echo "=============================================="
echo ""
echo "脚本路径: $REMOTE_PATH/scripts/"
echo "配置文件: $REMOTE_PATH/ab-test/configs/"
echo "数据输出: $REMOTE_PATH/output/"
echo ""
echo "常用命令:"
echo "  # 执行产品销量分析"
echo "  ssh $USER@$SERVER '$REMOTE_PATH/scripts/product-sales-rank.sh'"
echo ""
echo "  # 执行所有分析脚本"
echo "  ssh $USER@$SERVER 'for f in $REMOTE_PATH/scripts/*.sh; do bash \$f; done'"
echo ""
echo "  # 查看A/B测试配置"
echo "  ssh $USER@$SERVER 'ls $REMOTE_PATH/ab-test/configs/'"
echo "=============================================="
