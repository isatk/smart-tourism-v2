<?php
// 检查飞悦旅游模块配置
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // 检查飞悦旅游相关表
    $tables = ['ims_fyly_sun_account', 'ims_fyly_sun_scenic', 'ims_fyly_sun_hotel', 'ims_fyly_sun_goods'];
    
    echo "=== 飞悦旅游模块数据表 ===\n\n";
    
    foreach ($tables as $table) {
        $stmt = $pdo->query("SELECT COUNT(*) FROM `$table`");
        $count = $stmt->fetchColumn();
        echo "$table: $count 条记录\n";
    }
    
    echo "\n=== 检查账号配置 ===\n";
    $stmt = $pdo->query("SELECT * FROM ims_fyly_sun_account LIMIT 1");
    $account = $stmt->fetch(PDO::FETCH_ASSOC);
    if ($account) {
        print_r($account);
    } else {
        echo "暂无账号配置\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
