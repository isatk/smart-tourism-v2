<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
$result = pdo()->query("INSERT INTO `ims_users_profile` (uid, avatar) VALUES (1, '') ON DUPLICATE KEY UPDATE uid=uid");
echo "Insert result: " . ($result ? "SUCCESS" : "FAILED");
