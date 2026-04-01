<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
$pdo = pdo();
$stmt = $pdo->query("SHOW TABLES");
$tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
echo "Total tables: " . count($tables) . "\n";
$core_tables = array_filter($tables, function($t) { return strpos($t, 'ims_core') === 0; });
echo "Core tables:\n";
foreach ($core_tables as $t) echo "  $t\n";
