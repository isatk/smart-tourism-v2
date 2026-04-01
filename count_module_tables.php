<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    echo "=== 各模块表统计 ===\n\n";
    
    $modules = [
        'fyly_sun' => '飞悦旅游',
        'hawk_scenic' => '景区旅游',
        'kundian_farm' => '智慧农场',
        'we7_wmall' => '啦啦外卖',
        'ewei_shopv2' => '人人商城'
    ];
    
    foreach ($modules as $mod => $name) {
        $stmt = $pdo->query("SHOW TABLES LIKE 'ims_{$mod}_%'");
        $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
        $count = count($tables);
        echo "$name ($mod): $count 个表\n";
        
        if ($count > 0 && $count < 10) {
            foreach ($tables as $t) {
                echo "  - " . substr($t, 4) . "\n";
            }
        }
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
