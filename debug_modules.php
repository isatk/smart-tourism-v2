<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    echo "=== 检查 modules 表结构 ===\n";
    $cols = $pdo->query("DESCRIBE ims_modules")->fetchAll();
    print_r($cols);
    
    echo "\n\n=== modules 表内容 ===\n";
    $modules = $pdo->query("SELECT * FROM ims_modules")->fetchAll();
    foreach ($modules as $m) {
        print_r($m);
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
