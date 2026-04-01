<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
$cols = pdo()->query("DESCRIBE `ims_users_profile`")->fetchAll();
print_r($cols);
