<?php
define('IN_SYS', true);
define('IA_ROOT', '/www/wwwroot/tourist');

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';

require IA_ROOT . '/framework/bootstrap.inc.php';

echo "=== Test pdo_fetch with parameter ===\n\n";

$sql = 'SELECT * FROM ' . tablename('users') . ' WHERE uid = :uid LIMIT 1';
$params = [':uid' => 1];

echo "SQL: $sql\n";
echo "Params: " . json_encode($params) . "\n\n";

$record = pdo_fetch($sql, $params);
echo "pdo_fetch result:\n";
print_r($record);

// Try without param
$sql2 = 'SELECT * FROM ' . tablename('users') . ' WHERE uid = 1 LIMIT 1';
$record2 = pdo_fetch($sql2);
echo "\n\npdo_fetch without param result:\n";
print_r($record2);
