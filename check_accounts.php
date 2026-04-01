<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // Check uniaccount
    $stmt = $pdo->query("SELECT * FROM ims_uni_account LIMIT 5");
    $accounts = $stmt->fetchAll(PDO::FETCH_ASSOC);
    echo "=== ims_uni_account ===\n";
    echo "Count: " . count($accounts) . "\n";
    if (count($accounts) > 0) {
        print_r($accounts[0]);
    }
    
    // Check account users
    echo "\n=== ims_uni_account_users ===\n";
    $stmt = $pdo->query("SELECT * FROM ims_uni_account_users LIMIT 5");
    $au = $stmt->fetchAll(PDO::FETCH_ASSOC);
    echo "Count: " . count($au) . "\n";
    if (count($au) > 0) {
        print_r($au[0]);
    }
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
