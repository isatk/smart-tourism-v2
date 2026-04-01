<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);
define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';
echo "Step1 ";
$pdo = pdo();
echo "Step2 ";
var_dump($pdo);
echo "Step3 ";
