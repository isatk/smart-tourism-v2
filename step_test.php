<?php
echo "Test starting\n";
$start = microtime(true);

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';

echo "Defining IA_ROOT\n";
define('IA_ROOT', '/www/wwwroot/tourist');

echo "Including bootstrap\n";
require IA_ROOT . '/framework/bootstrap.inc.php';

$end = microtime(true);
echo "Bootstrap loaded in " . ($end - $start) . "s\n";

echo "Authkey: " . ($_W['config']['setting']['authkey'] ?? 'NOT SET') . "\n";
