<?php
// 模拟微擎的密码验证
$password = 'admin123';
$salt = 'ce688349';
$authkey = '04099aca43aff4b7';

// 微擎的user_hash算法
$passwordinput = "{$password}-{$salt}-{$authkey}";
$hash = sha1($passwordinput);

echo "Input: $passwordinput\n";
echo "Hash: $hash\n";

// 从数据库读取当前哈希
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$result = $mysqli->query("SELECT password FROM ims_users WHERE uid = 1");
$user = $result->fetch_assoc();
echo "DB hash: " . $user['password'] . "\n";
echo "Match: " . ($hash == $user['password'] ? 'YES' : 'NO') . "\n";

// 现在模拟完整的user_single验证流程
echo "\n=== Simulating user_single ===\n";
echo "Step 1: Get user by username 'admin'\n";

// 模拟SQL查询
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin' LIMIT 1");
$record = $result->fetch_assoc();

if (empty($record)) {
    echo "User not found!\n";
    exit;
}

echo "User found: uid=" . $record['uid'] . ", status=" . $record['status'] . "\n";

echo "\nStep 2: Verify password\n";
$verify_hash = sha1($password . '-' . $record['salt'] . '-' . $authkey);
echo "Computed hash: $verify_hash\n";
echo "Stored hash: " . $record['password'] . "\n";
echo "Match: " . ($verify_hash == $record['password'] ? 'YES' : 'NO') . "\n";
