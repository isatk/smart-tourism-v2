<?php
error_reporting(0);
ini_set('display_errors', 0);

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';

define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';

echo "Bootstrap loaded\n";
echo "Authkey: " . $_W['config']['setting']['authkey'] . "\n";
