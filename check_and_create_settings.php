<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
echo "1<br>";
$pdo = pdo();
echo "2<br>";
$stmt = $pdo->query("SHOW TABLES LIKE 'ims_core_settings'");
echo "3<br>";
$exists = $stmt->fetch();
echo "4 exists: " . ($exists ? "YES" : "NO") . "<br>";
if (!$exists) {
    echo "5 Creating table...<br>";
    $sql = "CREATE TABLE `ims_core_settings` (
      `key` varchar(100) NOT NULL DEFAULT '',
      `value` text,
      PRIMARY KEY (`key`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8";
    try {
        $pdo->exec($sql);
        echo "6 Table created!<br>";
    } catch (Exception $e) {
        echo "6 Error: " . $e->getMessage() . "<br>";
    }
}
echo "7 Done<br>";
