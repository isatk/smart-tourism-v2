<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查所有包含users的表
$result = $mysqli->query("SHOW TABLES LIKE '%users%'");
echo "Tables with 'users':\n";
while ($row = $result->fetch_row()) {
    echo "- $row[0]\n";
}

// 检查users表
$result = $mysqli->query("SELECT COUNT(*) as cnt FROM ims_users");
if ($result) {
    $row = $result->fetch_assoc();
    echo "\nims_users count: " . $row['cnt'] . "\n";
}

// 检查users表结构和数据
$result = $mysqli->query("DESCRIBE ims_users");
echo "\nims_users structure:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['Field']}: {$row['Type']} (Default: {$row['Default']})\n";
}
