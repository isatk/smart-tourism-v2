<?php
define('IN_SYS', true);
define('IA_ROOT', '/www/wwwroot/tourist');

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';

require IA_ROOT . '/framework/bootstrap.inc.php';

echo "=== Debug tablename ===\n\n";

echo "tablename('users'): " . tablename('users') . "\n";
echo "tablename('users_profile'): " . tablename('users_profile') . "\n\n";

// Test pdo_fetch
$sql = 'SELECT * FROM ' . tablename('users') . ' WHERE uid = 1';
echo "SQL: $sql\n\n";

$record = pdo_fetch($sql);
echo "pdo_fetch result:\n";
print_r($record);
