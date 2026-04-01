<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // Get all tables
    $stmt = $pdo->query("SHOW TABLES");
    $all_tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    
    echo "=== 所有数据表 (" . count($all_tables) . "个) ===\n\n";
    
    // Filter tables that might be from fyly module
    $fyly_tables = [];
    foreach ($all_tables as $table) {
        if (strpos($table, 'fyly') !== false || strpos($table, 'travel') !== false || strpos($table, 'tour') !== false) {
            $fyly_tables[] = $table;
        }
    }
    
    echo "=== 可能属于飞悦/旅游模块的表 ===\n";
    if (count($fyly_tables) > 0) {
        foreach ($fyly_tables as $t) {
            $cnt = $pdo->query("SELECT COUNT(*) FROM `$t`")->fetchColumn();
            echo "$cnt - $t\n";
        }
    } else {
        echo "未找到\n";
    }
    
    echo "\n=== 最近创建的表（可能是模块表）===\n";
    $recent = array_slice($all_tables, -30);
    foreach ($recent as $t) {
        echo "$t\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
