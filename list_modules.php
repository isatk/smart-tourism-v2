<?php
// Get installed modules from the database
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // Get modules
    $stmt = $pdo->query("SELECT * FROM ims_modules ORDER BY id");
    $modules = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    echo "=== 已安装模块 ===\n";
    echo "共 " . count($modules) . " 个模块\n\n";
    
    foreach ($modules as $m) {
        echo "名称: {$m['name']}\n";
        echo "标识: {$m['identity']}\n";
        echo "版本: {$m['version']}\n";
        echo "---\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
