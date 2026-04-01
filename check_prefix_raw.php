<?php
$pdo = new PDO("mysql:host=127.0.0.1;dbname=weiqing;charset=utf8", "root", "Tourist2024!");
$stmt = $pdo->query("SHOW TABLES LIKE 'ims_tiny_wmall_%'");
$tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
echo "ims_tiny_wmall_ tables: " . count($tables) . "\n";

$stmt = $pdo->query("SHOW TABLES LIKE 'ims_wmall_%'");
$tables2 = $stmt->fetchAll(PDO::FETCH_COLUMN);
echo "ims_wmall_ tables: " . count($tables2) . "\n";
