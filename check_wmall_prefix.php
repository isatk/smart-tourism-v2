<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
$pdo = pdo();
$stmt = $pdo->query("SHOW TABLES LIKE 'ims_tiny_wmall_%'");
$tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
echo "ims_tiny_wmall_ tables: " . count($tables) . "\n";

$stmt = $pdo->query("SHOW TABLES LIKE 'ims_wmall_%'");
$tables2 = $stmt->fetchAll(PDO::FETCH_COLUMN);
echo "ims_wmall_ tables: " . count($tables2) . "\n";
