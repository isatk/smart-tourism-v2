<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // Get all fyly_sun tables
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_fyly_sun%'");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    
    echo "=== 飞悦旅游相关表 (".count($tables)."个) ===\n\n";
    
    foreach ($tables as $table) {
        $cnt = $pdo->query("SELECT COUNT(*) FROM `$table`")->fetchColumn();
        echo "$cnt - $table\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
