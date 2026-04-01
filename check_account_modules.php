<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    echo "=== 公众号模块分配情况 ===\n\n";
    
    // 检查 uni_account_modules 表结构
    echo "表结构:\n";
    $cols = $pdo->query("DESCRIBE ims_uni_account_modules")->fetchAll();
    foreach ($cols as $c) {
        echo "  {$c['Field']}: {$c['Type']}\n";
    }
    
    echo "\n\n所有分配记录:\n";
    $records = $pdo->query("SELECT * FROM ims_uni_account_modules")->fetchAll();
    foreach ($records as $r) {
        echo "\n记录 ID: {$r['id']}\n";
        echo "  uniacid: {$r['uniacid']}\n";
        echo "  module: {$r['module']}\n";
        echo "  enabled: {$r['enabled']}\n";
        echo "  issystem: {$r['issystem']}\n";
    }
    
    echo "\n\n检查 hawk_scenic 模块:\n";
    $stmt = $pdo->prepare("SELECT * FROM ims_uni_account_modules WHERE module = ?");
    $stmt->execute(['hawk_scenic']);
    $mod = $stmt->fetch();
    print_r($mod);
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
