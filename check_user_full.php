<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查users表结构
$result = $mysqli->query("DESCRIBE ims_users");
echo "ims_users columns:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['Field']}: {$row['Type']}\n";
}

// 检查uid=1的完整记录
$result = $mysqli->query("SELECT * FROM ims_users WHERE uid = 1");
if ($row = $result->fetch_assoc()) {
    echo "\nAdmin user (uid=1):\n";
    foreach ($row as $k => $v) {
        echo "- $k: $v\n";
    }
}
