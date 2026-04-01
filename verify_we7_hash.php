<?php
// 验证微擎密码算法
$password = 'admin123';
$salt = 'ce688349';
$authkey = '04099aca43aff4b7';

// 计算哈希
$hash = sha1($password . '-' . $salt . '-' . $authkey);

echo "Expected hash: $hash\n";

// 从数据库读取当前哈希
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$result = $mysqli->query("SELECT password, salt FROM ims_users WHERE uid = 1");
$user = $result->fetch_assoc();
echo "DB hash: " . $user['password'] . "\n";
echo "DB salt: " . $user['salt'] . "\n";
echo "Match: " . ($hash == $user['password'] ? 'YES' : 'NO') . "\n";

// 也检查一下另一种算法
$hash2 = md5($password . $salt);
echo "\nAlternative hash (md5): $hash2\n";

// 检查user_register_type中的USER_STATUS_CHECK等常量
echo "\nStatus values:\n";
echo "USER_STATUS_NORMAL: 1\n";
echo "USER_STATUS_CHECK: 2\n";
echo "USER_STATUS_BAN: 0\n";
