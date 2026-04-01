<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
$pdo = pdo();
$stmt = $pdo->query("SHOW TABLES LIKE 'ims_core%'");
$tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
echo "Core tables:\n";
print_r($tables);
