<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查core_cache中的setting值
$result = $mysqli->query("SELECT * FROM ims_core_cache WHERE `key` = 'we7:setting'");
if ($row = $result->fetch_assoc()) {
    echo "we7:setting value:\n";
    echo $row['value'] . "\n";
    echo "\nSerialized: ";
    var_dump(unserialize($row['value']));
}

// 检查是否有system_authorize或类似的设置
$result = $mysqli->query("SELECT * FROM ims_core_cache WHERE `key` LIKE '%authorize%'");
echo "\nAuthorize settings:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['key']}: " . substr($row['value'], 0, 100) . "\n";
}

// 检查用户表的uid=1记录
$result = $mysqli->query("SELECT uid, username, status, type, role FROM ims_users WHERE uid = 1");
if ($row = $result->fetch_assoc()) {
    echo "\nAdmin user (uid=1):\n";
    print_r($row);
}
