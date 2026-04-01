<?php
define('IN_SYS', true);
define('IA_ROOT', '/www/wwwroot/tourist');

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';

require IA_ROOT . '/framework/bootstrap.inc.php';
// Don't load bootstrap.sys.inc.php yet

echo "=== After bootstrap.inc.php only ===\n\n";

// Get user by uid directly
$sql = 'SELECT * FROM ' . tablename('users') . ' WHERE uid = 1';
$record = pdo_fetch($sql);
echo "pdo_fetch result (just bootstrap.inc.php):\n";
print_r($record);

echo "\n\nNow loading bootstrap.sys.inc.php...\n\n";
require IA_ROOT . '/web/common/bootstrap.sys.inc.php';

// Try again
$sql = 'SELECT * FROM ' . tablename('users') . ' WHERE uid = 1';
$record2 = pdo_fetch($sql);
echo "pdo_fetch result (after bootstrap.sys.inc.php):\n";
print_r($record2);
