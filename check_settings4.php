<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查thirdlogin设置 - 注意表前缀是 ims_ims_
$result = $mysqli->query("SELECT * FROM ims_ims_core_settings WHERE `key` = 'thirdlogin' LIMIT 1");
if ($row = $result->fetch_assoc()) {
    echo "Thirdlogin setting:\n";
    var_dump(json_decode($row['value'], true));
} else {
    echo "No thirdlogin setting found\n";
}

// 检查用户状态
$result = $mysqli->query("SELECT uid, username, status, type FROM ims_users WHERE username = 'admin'");
if ($row = $result->fetch_assoc()) {
    echo "\nUser status:\n";
    print_r($row);
}

// 检查setting表的key
$result = $mysqli->query("SELECT `key` FROM ims_ims_core_settings LIMIT 10");
echo "\nAll settings keys:\n";
while ($row = $result->fetch_row()) {
    echo "- {$row[0]}\n";
}
