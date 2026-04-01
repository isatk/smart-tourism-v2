<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
echo "1<br>";
$pdo = pdo();
echo "2<br>";
$sql = "CREATE TABLE IF NOT EXISTS `ims_core_settings` (
  `key` varchar(100) NOT NULL DEFAULT '',
  `value` text,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8";
echo "3<br>";
try {
    $result = $pdo->exec($sql);
    echo "4 Result: $result<br>";
} catch (Exception $e) {
    echo "5 Error: " . $e->getMessage() . "<br>";
}
echo "6 Done<br>";
