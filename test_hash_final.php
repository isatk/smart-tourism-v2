<?php
error_reporting(0);
ini_set('display_errors', 0);

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Mozilla/5.0';

if (!defined('IA_ROOT')) {
    define('IA_ROOT', '/www/wwwroot/tourist');
}

require IA_ROOT . '/framework/bootstrap.inc.php';

echo "Bootstrap loaded\n";
echo "Authkey: " . $_W['config']['setting']['authkey'] . "\n";
echo "Testing user_hash function...\n";

$password = 'admin123';
$salt = 'fbfae86c';
$hash = user_hash($password, $salt);
echo "Hash for newadmin: $hash\n";
