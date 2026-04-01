#!/bin/bash
# ==========================================
# Prometheus + Grafana 监控安装脚本
# ==========================================

set -e
set -o pipefail

LOG_FILE="/var/log/prometheus_install.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a ${LOG_FILE}
}

log "========== Prometheus + Grafana 安装开始 =========="

# 1. 安装 mysqld_exporter
log "安装 mysqld_exporter..."
cd /tmp
wget https://github.com/prometheus/mysqld_exporter/releases/download/v0.15.0/mysqld_exporter-0.15.0.linux-amd64.tar.gz
tar xzf mysqld_exporter-0.15.0.linux-amd64.tar.gz
mv mysqld_exporter-0.15.0.linux-amd64/mysqld_exporter /usr/local/bin/
chmod +x /usr/local/bin/mysqld_exporter

# 创建 exporter 配置
cat > /etc/mysql_exporter.cnf << 'EOF'
[client]
user=root
password=Tourist2024!
EOF

# 创建 systemd 服务
cat > /etc/systemd/system/mysql-exporter.service << 'EOF'
[Unit]
Description=MySQL Exporter
After=network.target mysql.service

[Service]
Type=simple
ExecStart=/usr/local/bin/mysqld_exporter --config.my-cnf=/etc/mysql_exporter.cnf
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable mysql-exporter
systemctl start mysql-exporter

log "mysqld_exporter 已安装并启动"

# 2. 安装 Prometheus
log "安装 Prometheus..."
wget https://github.com/prometheus/prometheus/releases/download/v2.47.0/prometheus-2.47.0.linux-amd64.tar.gz
tar xzf prometheus-2.47.0.linux-amd64.tar.gz
mv prometheus-2.47.0.linux-amd64 /opt/prometheus

# 配置 Prometheus
cat > /opt/prometheus/prometheus.yml << 'EOF'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'mysql'
    static_configs:
      - targets: ['localhost:9104']
EOF

cat > /etc/systemd/system/prometheus.service << 'EOF'
[Unit]
Description=Prometheus
After=network.target

[Service]
Type=simple
ExecStart=/opt/prometheus/prometheus --config.file=/opt/prometheus/prometheus.yml --storage.tsdb.path=/data/prometheus
Restart=always

[Install]
WantedBy=multi-user.target
EOF

mkdir -p /data/prometheus
systemctl daemon-reload
systemctl enable prometheus
systemctl start prometheus

log "Prometheus 已安装"

# 3. 安装 Grafana
log "安装 Grafana..."
apt-get install -y grafana
systemctl enable grafana-server
systemctl start grafana-server

log "Grafana 已安装"
log ""
log "========== 安装完成 =========="
log "访问地址:"
log "  Prometheus: http://192.168.1.5:9090"
log "  Grafana:    http://192.168.1.5:3000"
log "  Exporter:   http://192.168.1.5:9104"
log ""
log "默认账号: admin / admin"
