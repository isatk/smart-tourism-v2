<?php
define('IN_IA', true);

// 读取配置
$config = include '/www/wwwroot/tourist/data/config.php';

echo "Config structure:\n";
echo "Top level keys: " . implode(', ', array_keys($config)) . "\n\n";

if (isset($config['config'])) {
    echo "config key exists:\n";
    echo "  setting keys: " . implode(', ', array_keys($config['config']['setting'] ?? [])) . "\n";
    echo "  authkey: " . ($config['config']['setting']['authkey'] ?? 'NOT SET') . "\n";
} else {
    echo "No 'config' key, checking 'setting':\n";
    if (isset($config['setting'])) {
        echo "  setting keys: " . implode(', ', array_keys($config['setting'])) . "\n";
        echo "  authkey: " . ($config['setting']['authkey'] ?? 'NOT SET') . "\n";
    } else {
        echo "No 'setting' key either\n";
        echo "Actual config:\n";
        print_r($config);
    }
}
