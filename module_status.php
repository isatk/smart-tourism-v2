<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    echo "=== 已安装模块 ===\n";
    $modules = $pdo->query("SELECT * FROM ims_modules")->fetchAll();
    foreach ($modules as $m) {
        echo "\n名称: {$m['title']}\n";
        echo "标识: {$m['name']}\n";
        echo "版本: {$m['version']}\n";
        echo "目录: {$m['dictionary']}\n";
    }
    
    echo "\n\n=== 公众号已启用的模块 ===\n";
    $enabled = $pdo->query("SELECT * FROM ims_uni_account_modules WHERE uniacid=1")->fetchAll();
    echo "共 " . count($enabled) . " 个已启用\n";
    foreach ($enabled as $e) {
        echo "- {$e['module']}\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
