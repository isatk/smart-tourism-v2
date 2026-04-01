<?php
define('IN_IA', true);

// 读取配置
$result = include '/www/wwwroot/tourist/data/config.php';

echo "Config type: " . gettype($result) . "\n";
echo "Config value: ";
var_dump($result);
