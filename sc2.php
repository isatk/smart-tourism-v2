<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';
try {
    $pdo = pdo();
    $stmt = $pdo->query("DESCRIBE `ims_users_profile`");
    $cols = $stmt->fetchAll(PDO::FETCH_ASSOC);
    echo "Columns:\n";
    print_r($cols);
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
