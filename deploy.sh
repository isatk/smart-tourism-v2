#!/bin/bash
# ============================================
# 智慧旅游 - 部署脚本
# 适用系统：Ubuntu 20.04+ / Debian 11+ / CentOS 8+
# ============================================

set -e

echo "============================================"
echo "   智慧旅游管理后台 - 部署脚本"
echo "============================================"

# ---------- 颜色定义 ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ---------- 路径配置 ----------
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

# ---------- 检查 .env ----------
if [ ! -f "$PROJECT_DIR/.env" ]; then
    echo -e "${YELLOW}[警告] .env 文件不存在，将使用 .env.example 模板创建${NC}"
    cp "$PROJECT_DIR/.env.example" "$PROJECT_DIR/.env"
    echo -e "${YELLOW}请编辑 .env 文件设置安全密码和 JWT Secret！${NC}"
    exit 1
fi

# ---------- 安装 Docker ----------
install_docker() {
    echo -e "${GREEN}[1/6] 检查并安装 Docker...${NC}"

    if command -v docker &> /dev/null; then
        echo -e "${GREEN}Docker 已安装: $(docker --version)${NC}"
    else
        echo -e "${YELLOW}正在安装 Docker...${NC}"
        curl -fsSL https://get.docker.com | sh
        systemctl --user enable docker
        systemctl --user start docker
        usermod -aG docker $USER || true
        echo -e "${GREEN}Docker 安装完成${NC}"
    fi
}

# ---------- 安装 Docker Compose ----------
install_docker_compose() {
    echo -e "${GREEN}[2/6] 检查并安装 Docker Compose...${NC}"

    if command -v docker-compose &> /dev/null; then
        echo -e "${GREEN}Docker Compose 已安装: $(docker-compose --version)${NC}"
    else
        echo -e "${YELLOW}正在安装 Docker Compose v2...${NC}"
        mkdir -p /usr/local/bin
        curl -L "https://github.com/docker/compose/releases/download/v2.24.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
        chmod +x /usr/local/bin/docker-compose
        ln -sf /usr/local/bin/docker-compose /usr/bin/docker-compose
        echo -e "${GREEN}Docker Compose 安装完成${NC}"
    fi
}

# ---------- 安装 Nginx ----------
install_nginx() {
    echo -e "${GREEN}[3/6] 检查 Nginx...${NC}"

    if command -v nginx &> /dev/null; then
        echo -e "${GREEN}Nginx 已安装: $(nginx -v 2>&1)${NC}"
    else
        echo -e "${YELLOW}正在安装 Nginx...${NC}"
        if command -v apt-get &> /dev/null; then
            apt-get update && apt-get install -y nginx
        elif command -v yum &> /dev/null; then
            yum install -y nginx
        fi
        echo -e "${GREEN}Nginx 安装完成${NC}"
    fi
}

# ---------- 配置 Nginx 反向代理 ----------
configure_nginx() {
    echo -e "${GREEN}[4/6] 配置 Nginx 反向代理...${NC}"

    # 备份原配置
    [ -f /etc/nginx/sites-available/default ] && cp /etc/nginx/sites-available/default /etc/nginx/sites-available/default.bak.$(date +%s)

    cat > /etc/nginx/sites-available/tourist-admin << 'EOF'
server {
    listen 80;
    server_name localhost;

    root /usr/share/nginx/html;
    index index.html;

    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
    gzip_min_length 1000;

    # 前端路由 — SPA 支持
    location / {
        try_files $uri $uri/ /index.html;
    }

    # 管理后台 API
    location /api/ {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # 用户端 API
    location /user-api/ {
        rewrite ^/user-api/(.*) /$1 break;
        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # 上传文件
    location /uploads/ {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        root /usr/share/nginx/html;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }

    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
}
EOF

    # 启用站点
    ln -sf /etc/nginx/sites-available/tourist-admin /etc/nginx/sites-enabled/tourist-admin
    rm -f /etc/nginx/sites-enabled/default

    # 检查配置并重载
    nginx -t && systemctl reload nginx
    echo -e "${GREEN}Nginx 配置完成${NC}"
}

# ---------- 构建并启动容器 ----------
deploy_containers() {
    echo -e "${GREEN}[5/6] 构建并启动容器...${NC}"

    # 拉取基础镜像
    docker-compose pull

    # 构建自定义镜像
    docker-compose build --parallel

    # 启动所有服务
    docker-compose up -d

    echo -e "${GREEN}容器启动完成${NC}"
}

# ---------- 等待数据库就绪 ----------
wait_for_database() {
    echo -e "${GREEN}[6/6] 等待数据库就绪...${NC}"

    for i in {1..30}; do
        if docker exec tourist-mysql mysqladmin ping -h localhost -u root -p"$MYSQL_ROOT_PASSWORD" &> /dev/null; then
            echo -e "${GREEN}数据库已就绪！${NC}"
            return 0
        fi
        echo -e "${YELLOW}等待数据库启动... ($i/30)${NC}"
        sleep 2
    done

    echo -e "${RED}数据库启动超时，请检查日志：docker-compose logs mysql${NC}"
    return 1
}

# ---------- 初始化数据库 ----------
init_database() {
    echo -e "${GREEN}初始化数据库...${NC}"
    docker exec -i tourist-mysql mysql -u root -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE" < "$PROJECT_DIR/database/schema.sql"
    echo -e "${GREEN}数据库初始化完成${NC}"
}

# ---------- 显示状态 ----------
show_status() {
    echo ""
    echo "============================================"
    echo -e "   ${GREEN}部署完成！服务状态：${NC}"
    echo "============================================"
    docker-compose ps
    echo ""
    echo -e "${GREEN}访问地址：${NC}"
    echo -e "  管理后台: http://$(hostname -I | awk '{print $1}')"
    echo -e "  API 服务: http://$(hostname -I | awk '{print $1}'):3000"
    echo -e "  用户端 API: http://$(hostname -I | awk '{print $1}'):3001"
    echo ""
    echo -e "${YELLOW}常用命令：${NC}"
    echo "  查看日志:   docker-compose logs -f"
    echo "  重启服务:   docker-compose restart"
    echo "  停止服务:   docker-compose down"
    echo "  更新部署:   ./deploy.sh"
    echo ""
}

# ---------- 主流程 ----------
install_docker
install_docker_compose
install_nginx
configure_nginx
deploy_containers
wait_for_database
init_database
show_status
