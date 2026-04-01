<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';

echo "=== Check profile table ===\n\n";

// Get table name
$table = tablename('users_profile');
echo "Table name: $table\n\n";

// Try to describe directly
$sql = "DESCRIBE `ims_users_profile`";
$cols = pdo()->query($sql)->fetchAll(PDO::FETCH_ASSOC);
echo "Columns in ims_users_profile:\n";
print_r($cols);

// Check if uid column exists and has the right type
echo "\n\nCheck uid column type:\n";
$sql2 = "SELECT COLUMN_TYPE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'weiqing' AND TABLE_NAME = 'ims_users_profile' AND COLUMN_NAME = 'uid'";
$type = pdo()->query($sql2)->fetch(PDO::FETCH_COLUMN);
echo "uid type: $type\n";

// Check if there are any rows with uid=1
echo "\n\nCheck if profile exists for uid=1:\n";
$sql3 = "SELECT * FROM `ims_users_profile` WHERE uid = 1";
$profile = pdo()->query($sql3)->fetch(PDO::FETCH_ASSOC);
print_r($profile);
