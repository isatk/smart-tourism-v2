<?php
// 使用正确的微擎算法重置admin密码
$password = 'admin123';
$salt = 'ce688349';
$authkey = '04099aca43aff4b7';

// 微擎密码算法: sha1($password . '-' . $salt . '-' . $authkey)
$hash = sha1($password . '-' . $salt . '-' . $authkey);

echo "Password: $password\n";
echo "Salt: $salt\n";
echo "Authkey: $authkey\n";
echo "Hash: $hash\n";

// 使用mysqli直接更新
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$sql = "UPDATE ims_users SET password = '$hash' WHERE uid = 1";
if ($mysqli->query($sql)) {
    echo "\n[OK] Password updated successfully!\n";
    echo "Username: admin\n";
    echo "Password: admin123\n";
} else {
    echo "\n[ERROR] " . $mysqli->error . "\n";
}
$mysqli->close();
