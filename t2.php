<?php
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
$r = pdo()->query("SELECT * FROM `ims_users_profile` WHERE uid=1")->fetch();
echo $r ? json_encode($r) : "EMPTY";
