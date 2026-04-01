<?php
// 直接检查数据库中的密码格式
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$result = $mysqli->query("SELECT uid, username, password, salt FROM ims_users WHERE uid = 1");
$user = $result->fetch_assoc();
echo "Admin user data:\n";
echo "UID: {$user['uid']}\n";
echo "Username: {$user['username']}\n";
echo "Salt: {$user['salt']}\n";
echo "Password hash: {$user['password']}\n";

// 微擎密码格式: md5(md5(password) + salt)
// 测试几个常见密码
$test_passwords = ['admin123', 'admin', 'password', '123456'];
foreach ($test_passwords as $pwd) {
    $hash = md5(md5($pwd) . $user['salt']);
    echo "\nTest '$pwd': $hash\n";
    echo ($hash == $user['password']) ? "  ✅ MATCH!" : "  ❌ No match";
}
