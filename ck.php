<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
$pdo = pdo();
$stmt = $pdo->query("SHOW TABLES LIKE 'ims_core_settings'");
$exists = $stmt->fetch();
echo $exists ? "EXISTS" : "NOT_EXISTS";
