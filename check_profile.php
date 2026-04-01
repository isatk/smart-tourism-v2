<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';

echo "=== Check users_profile ===\n\n";

$sql = 'DESCRIBE ' . tablename('users_profile');
$cols = pdo_fetchall($sql);
echo "Columns in users_profile:\n";
print_r($cols);

echo "\n\nCount rows:\n";
$count = pdo_fetchcolumn('SELECT COUNT(*) FROM ' . tablename('users_profile'));
echo "Row count: $count\n";

echo "\n\nFirst row:\n";
$row = pdo_fetch('SELECT * FROM ' . tablename('users_profile') . ' LIMIT 1');
print_r($row);
