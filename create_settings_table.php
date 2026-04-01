<?php
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';

echo "Creating ims_core_settings table...\n";

$sql = "CREATE TABLE IF NOT EXISTS `ims_core_settings` (
  `key` varchar(100) NOT NULL DEFAULT '',
  `value` text,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8";

$pdo = pdo();
$result = $pdo->exec($sql);

if ($result !== false) {
    echo "Table created successfully!\n";
} else {
    echo "Error creating table: " . implode("\n", $pdo->errorInfo()) . "\n";
}
