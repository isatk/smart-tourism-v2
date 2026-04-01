<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // 模块标识
    $modules = ['hawk_scenic', 'fyly_sun', 'kundian_farm', 'we7_wmall', 'ewei_shopv2'];
    
    echo "=== 各模块数据表检查 ===\n\n";
    
    foreach ($modules as $mod) {
        // 查找包含此模块标识的表
        $stmt = $pdo->query("SHOW TABLES LIKE '%$mod%'");
        $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
        
        echo "【$mod】共 " . count($tables) . " 个表\n";
        
        // 统计每表的记录数
        $total = 0;
        foreach ($tables as $t) {
            $cnt = $pdo->query("SELECT COUNT(*) FROM `$t`")->fetchColumn();
            $total += $cnt;
            if ($cnt > 0) echo "  $cnt - $t\n";
        }
        echo "  总记录数: $total\n\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
