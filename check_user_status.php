<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $stmt = $pdo->prepare("SELECT uid, username, type, status FROM ims_users WHERE uid = 1");
    $stmt->execute();
    $row = $stmt->fetch(PDO::FETCH_ASSOC);
    echo "uid: {$row['uid']}\n";
    echo "username: {$row['username']}\n";
    echo "type: {$row['type']}\n";
    echo "status: {$row['status']}\n";
    echo "\nstatus含义:\n";
    echo "0 = 未激活\n";
    echo "1 = 正常\n";
    echo "2 = 审核中\n";
    echo "3 = 禁用\n";
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
