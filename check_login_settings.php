<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查所有设置相关的表
$result = $mysqli->query("SHOW TABLES LIKE '%setting%'");
echo "Setting tables:\n";
while ($row = $result->fetch_row()) {
    echo "- $row[0]\n";
}

// 检查core_cache表
$result = $mysqli->query("SHOW TABLES LIKE '%core_cache%'");
echo "\nCache tables:\n";
while ($row = $result->fetch_row()) {
    echo "- $row[0]\n";
}

// 检查是否有系统设置影响登录
$result = $mysqli->query("SELECT * FROM ims_core_cache WHERE key LIKE '%login%' OR key LIKE '%system%' LIMIT 10");
echo "\nLogin/System cache:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['key']}: {$row['value']}\n";
}

// 检查是否有任何thirdlogin相关设置
$result = $mysqli->query("SELECT * FROM ims_core_cache WHERE key LIKE '%third%' LIMIT 10");
echo "\nThird party settings:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['key']}: {$row['value']}\n";
}
