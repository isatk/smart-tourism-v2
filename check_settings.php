<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查thirdlogin设置
$result = $mysqli->query("SELECT * FROM ims_core_settings WHERE key = 'thirdlogin' LIMIT 1");
if ($row = $result->fetch_assoc()) {
    echo "Thirdlogin setting:\n";
    echo $row['value'] . "\n";
} else {
    echo "No thirdlogin setting found\n";
}

// 检查用户状态
$result = $mysqli->query("SELECT uid, username, status, type, verifyinfo FROM ims_users WHERE username = 'admin'");
if ($row = $result->fetch_assoc()) {
    echo "\nUser status:\n";
    print_r($row);
}

// 检查users表结构
$result = $mysqli->query("DESCRIBE ims_users");
echo "\nUsers table columns:\n";
while ($row = $result->fetch_assoc()) {
    if ($row['Field'] == 'status' || $row['Field'] == 'type' || $row['Field'] == 'verifyinfo') {
        echo $row['Field'] . " - " . $row['Type'] . " - Default: " . $row['Default'] . "\n";
    }
}
