<?php
echo "Test starting\n";

if (!defined('IA_ROOT')) {
    define('IA_ROOT', '/www/wwwroot/tourist');
}

echo "IA_ROOT defined\n";

require IA_ROOT . '/framework/bootstrap.inc.php';

echo "Bootstrap loaded\n";
echo "Authkey: " . $_W['config']['setting']['authkey'] . "\n";
