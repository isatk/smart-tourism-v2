<?php
// 正确重置admin密码
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');

// 使用正确的authkey
$authkey = '04099aca43aff4b7';
$password = 'admin123';
$salt = 'ce688349';

// 使用正确的算法重新计算哈希
$hash = sha1($password . '-' . $salt . '-' . $authkey);

echo "准备重置密码...\n";
echo "Authkey: $authkey\n";
echo "Salt: $salt\n";
echo "New hash: $hash\n";

// 更新密码
$sql = "UPDATE ims_users SET password = '$hash' WHERE uid = 1";
if ($mysqli->query($sql)) {
    echo "\n✅ 密码已重置!\n";
    echo "用户名: admin\n";
    echo "密码: admin123\n";
} else {
    echo "\n❌ 失败: " . $mysqli->error . "\n";
}

// 验证
$result = $mysqli->query("SELECT password FROM ims_users WHERE uid = 1");
$user = $result->fetch_assoc();
echo "\n验证新密码: " . ($user['password'] == $hash ? '✅ 匹配' : '❌ 不匹配') . "\n";
