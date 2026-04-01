<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);
define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';
echo "1";
$pdo = pdo();
echo "2";
$stmt = $pdo->query("DESCRIBE `ims_users_profile`");
echo "3";
$cols = $stmt->fetchAll();
echo "4";
print_r($cols);
echo "5";
