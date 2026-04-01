#!/bin/bash
# ============================================
# 智慧旅游 - 一键部署脚本
# 适用系统：Ubuntu 20.04+ / Debian 11+
# 适用于全新服务器，无需任何依赖
# ============================================

set -e

# ---------- 颜色定义 ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}============================================${NC}"
echo -e "${BLUE}  智慧旅游管理后台 - 一键部署脚本${NC}"
echo -e "${BLUE}============================================${NC}"
echo ""

# ---------- 前置检查 ----------
if [ "$(uname -s)" != "Linux" ]; then
    echo -e "${RED}[错误] 仅支持 Linux 系统${NC}"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}[提示] 建议使用 root 用户运行，或先执行: sudo su${NC}"
fi

# ---------- 路径配置 ----------
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

# ---------- 创建 .env ----------
create_env() {
    if [ ! -f "$PROJECT_DIR/.env" ]; then
        echo -e "${YELLOW}[1/7] 创建 .env 配置文件...${NC}"
        cp "$PROJECT_DIR/.env.example" "$PROJECT_DIR/.env"
        echo -e "${GREEN}已创建 .env，请根据需要修改以下配置：${NC}"
        echo "  - MYSQL_ROOT_PASSWORD"
        echo "  - MYSQL_DATABASE"
        echo "  - JWT_SECRET"
        echo ""
    else
        echo -e "${GREEN}[1/7] .env 已存在，跳过创建${NC}"
    fi
}

# ---------- 更新系统 ----------
update_system() {
    echo -e "${YELLOW}[2/7] 更新系统软件包...${NC}"
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get upgrade -y -qq
    echo -e "${GREEN}系统更新完成${NC}"
}

# ---------- 安装基础依赖 ----------
install_dependencies() {
    echo -e "${YELLOW}[3/7] 安装基础依赖（curl wget git）...${NC}"
    apt-get install -y -qq curl wget git ca-certificates gnupg lsb-release > /dev/null 2>&1
    echo -e "${GREEN}基础依赖安装完成${NC}"
}

# ---------- 安装 Docker ----------
install_docker() {
    echo -e "${YELLOW}[4/7] 安装 Docker Engine...${NC}"

    if command -v docker &> /dev/null; then
        echo -e "${GREEN}Docker 已安装: $(docker --version)${NC}"
    else
        # 卸载旧版本
        apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

        # 添加 Docker GPG 密钥
        mkdir -p /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

        # 添加 Docker 仓库
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

        # 安装 Docker
        apt-get update -qq
        apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin > /dev/null 2>&1

        # 启动 Docker
        systemctl --user enable docker 2>/dev/null || true
        systemctl start docker 2>/dev/null || true

        echo -e "${GREEN}Docker 安装完成: $(docker --version)${NC}"
    fi
}

# ---------- 配置防火墙 ----------
setup_firewall() {
    echo -e "${YELLOW}[5/7] 配置防火墙（UFW）...${NC}"

    if command -v ufw &> /dev/null; then
        ufw --force enable
        ufw allow ssh
        ufw allow 80/tcp
        ufw allow 443/tcp
        ufw allow 3000/tcp
        ufw allow 3001/tcp
        ufw reload
        echo -e "${GREEN}防火墙配置完成${NC}"
    else
        echo -e "${YELLOW}UFW 未安装，跳过防火墙配置${NC}"
    fi
}

# ---------- 构建并启动 ----------
build_and_start() {
    echo -e "${YELLOW}[6/7] 构建并启动 Docker 容器...${NC}"

    cd "$PROJECT_DIR"

    # 构建镜像（不使用缓存以确保最新）
    docker-compose build --no-cache

    # 启动服务
    docker-compose up -d

    echo -e "${GREEN}容器启动完成${NC}"
}

# ---------- 等待服务就绪 ----------
wait_ready() {
    echo -e "${YELLOW}[7/7] 等待服务就绪...${NC}"

    # 等待 MySQL
    for i in {1..30}; do
        MYSQL_PWD=$(grep MYSQL_ROOT_PASSWORD "$PROJECT_DIR/.env" | cut -d '=' -f2)
        if docker exec tourist-mysql mysqladmin ping -h localhost -u root -p"$MYSQL_PWD" &> /dev/null; then
            echo -e "${GREEN}  ✓ MySQL 已就绪${NC}"
            break
        fi
        echo -ne "${YELLOW}  等待 MySQL... ($i/30)\r${NC}"
        sleep 2
    done

    # 等待 API 服务
    for i in {1..20}; do
        if curl -sf http://localhost:3000/api/health > /dev/null 2>&1; then
            echo -e "${GREEN}  ✓ Admin API 已就绪${NC}"
            break
        fi
        echo -ne "${YELLOW}  等待 Admin API... ($i/20)\r${NC}"
        sleep 3
    done

    # 初始化数据库
    MYSQL_PWD=$(grep MYSQL_ROOT_PASSWORD "$PROJECT_DIR/.env" | cut -d '=' -f2)
    DB_NAME=$(grep MYSQL_DATABASE "$PROJECT_DIR/.env" | cut -d '=' -f2)
    docker exec -i tourist-mysql mysql -u root -p"$MYSQL_PWD" "$DB_NAME" < "$PROJECT_DIR/database/schema.sql" 2>/dev/null && echo -e "${GREEN}  ✓ 数据库初始化完成${NC}"

    echo ""
}

# ---------- 完成信息 ----------
show_complete() {
    SERVER_IP=$(hostname -I | awk '{print $1}')

    echo ""
    echo -e "${BLUE}============================================${NC}"
    echo -e "${GREEN}  🎉 部署成功！${NC}"
    echo -e "${BLUE}============================================${NC}"
    echo ""
    echo -e "  ${GREEN}管理后台:${NC}  http://$SERVER_IP"
    echo -e "  ${GREEN}Admin API:${NC}  http://$SERVER_IP:3000/api/health"
    echo -e "  ${GREEN}User API:${NC}   http://$SERVER_IP:3001/api/health"
    echo ""
    echo -e "${YELLOW}容器状态：${NC}"
    docker-compose ps
    echo ""
    echo -e "${YELLOW}后续维护命令：${NC}"
    echo "  重启所有服务:  docker-compose restart"
    echo "  查看日志:      docker-compose logs -f"
    echo "  停止服务:      docker-compose down"
    echo "  更新部署:      bash $PROJECT_DIR/one-click-deploy.sh"
    echo ""
}

# ---------- 主流程 ----------
create_env
update_system
install_dependencies
install_docker
setup_firewall
build_and_start
wait_ready
show_complete
