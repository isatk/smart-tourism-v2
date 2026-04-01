<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 检查core_cache表
$result = $mysqli->query("SELECT * FROM ims_core_cache LIMIT 20");
echo "Core cache entries:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['key']}: " . substr($row['value'], 0, 100) . "\n";
}

// 检查ims_ims_core_settings
$result = $mysqli->query("SELECT * FROM ims_ims_core_settings LIMIT 10");
echo "\nims_ims_core_settings:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['key']}: " . substr($row['value'], 0, 100) . "\n";
}
