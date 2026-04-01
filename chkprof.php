<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';

$table = tablename('users_profile');
echo "Table: $table\n";

$cols = pdo()->query("SHOW COLUMNS FROM `$table`")->fetchAll();
echo "Columns: " . count($cols) . "\n";

$profile = pdo()->query("SELECT * FROM `$table` WHERE uid = 1")->fetch();
echo "Profile for uid=1: " . ($profile ? json_encode($profile) : "NOT FOUND") . "\n";
