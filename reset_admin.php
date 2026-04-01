<?php
// 重置admin密码为 admin123
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');

echo "重置管理员密码...\n";

// 生成新的salt和password
$salt = bin2hex(random_bytes(4));
$password = md5(md5('admin123') . $salt);

$sql = "UPDATE ims_users SET password = '$password', salt = '$salt' WHERE uid = 1";
if ($mysqli->query($sql)) {
    echo "[OK] 管理员密码已重置\n";
    echo "  用户名: admin\n";
    echo "  密码: admin123\n";
} else {
    echo "[ERROR] " . $mysqli->error . "\n";
}
$mysqli->close();
