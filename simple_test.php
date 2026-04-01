<?php
echo "Test start\n";

// 连接数据库
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
echo "DB connected\n";

// 获取用户
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();
echo "User: {$user['username']}, status: {$user['status']}\n";

// 模拟user_hash函数
$authkey = '04099aca43aff4b7';
$hash = sha1('admin123' . '-' . $user['salt'] . '-' . $authkey);
echo "Hash: $hash\n";
echo "DB Hash: {$user['password']}\n";
echo "Match: " . ($hash == $user['password'] ? "YES" : "NO") . "\n";

echo "Test end\n";
