#!/bin/bash
mysql << 'EOF'
CREATE DATABASE IF NOT EXISTS tourist_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'tourist'@'localhost' IDENTIFIED BY 'Tourist2026!@#';
GRANT ALL PRIVILEGES ON tourist_db.* TO 'tourist'@'localhost';
FLUSH PRIVILEGES;
EOF
echo "Database created successfully"
