<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查core_cache表
$result = $mysqli->query("SHOW TABLES LIKE '%core%setting%'");
echo "Setting tables:\n";
while ($row = $result->fetch_row()) {
    echo "- $row[0]\n";
}

// 检查用户状态
$result = $mysqli->query("SELECT uid, username, status, type, verifyinfo FROM ims_users WHERE username = 'admin'");
if ($row = $result->fetch_assoc()) {
    echo "\nUser status:\n";
    print_r($row);
}
