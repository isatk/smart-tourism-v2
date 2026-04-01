<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "Connected!<br>";
    
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_core_settings'");
    $exists = $stmt->fetch();
    echo $exists ? "EXISTS" : "NOT_EXISTS";
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
