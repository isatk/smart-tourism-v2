<?php
define('IN_SYS', true);
define('IA_ROOT', '/www/wwwroot/tourist');

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';

require IA_ROOT . '/framework/bootstrap.inc.php';
require IA_ROOT . '/web/common/bootstrap.sys.inc.php';

echo "=== Debug user_single ===\n\n";

// Get user by uid directly
$sql = 'SELECT u.*, p.avatar FROM ' . tablename('users') . ' AS u LEFT JOIN '. tablename('users_profile') . ' AS p ON u.uid = p.uid WHERE u.uid = :uid LIMIT 1';
$params = [':uid' => 1];

echo "SQL: $sql\n\n";

$record = pdo_fetch($sql, $params);
echo "pdo_fetch result:\n";
print_r($record);

// Now check user_single
echo "\n\nuser_single(array('uid' => 1)):\n";
$user = user_single(array('uid' => 1));
print_r($user);
