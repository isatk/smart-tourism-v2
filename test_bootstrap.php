<?php
define('IN_SYS', true);
define('IA_ROOT', '/www/wwwroot/tourist');

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';

require IA_ROOT . '/framework/bootstrap.inc.php';
require IA_ROOT . '/web/common/bootstrap.sys.inc.php';

echo "=== Bootstrap验证 ===\n";
echo "uid: " . ($_W['uid'] ?? 'NULL') . "\n";
echo "username: " . ($_W['username'] ?? 'NULL') . "\n";
echo "isfounder: " . ($_W['isfounder'] ?? 'NULL') . "\n";
echo "user: " . (is_array($_W['user']) ? json_encode($_W['user']) : 'NULL') . "\n";
