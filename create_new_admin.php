<?php
// 创建全新的管理员账号
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');

// 创建新账号，密码是admin123
$password = 'admin123';
$salt = bin2hex(random_bytes(4));  // 随机salt
$authkey = '04099aca43aff4b7';
$hash = sha1($password . '-' . $salt . '-' . $authkey);

echo "创建新管理员账号...\n";
echo "密码: $password\n";
echo "Salt: $salt\n";
echo "Hash: $hash\n\n";

// 检查是否已存在
$result = $mysqli->query("SELECT uid FROM ims_users WHERE username = 'newadmin'");
if ($result->fetch_row()) {
    echo "用户已存在，更新密码...\n";
    $sql = "UPDATE ims_users SET password='$hash', salt='$salt', status=1 WHERE username='newadmin'";
} else {
    echo "创建新用户...\n";
    $sql = "INSERT INTO ims_users (username, password, salt, status, type, founder_groupid, joindate) 
            VALUES ('newadmin', '$hash', '$salt', 1, 1, 1, " . time() . ")";
}

if ($mysqli->query($sql)) {
    echo "✅ 账号创建成功!\n";
    echo "用户名: newadmin\n";
    echo "密码: admin123\n";
} else {
    echo "❌ 失败: " . $mysqli->error . "\n";
}

// 验证
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'newadmin'");
$user = $result->fetch_assoc();
echo "\n验证用户信息:\n";
echo "- uid: {$user['uid']}\n";
echo "- username: {$user['username']}\n";
echo "- status: {$user['status']}\n";
echo "- type: {$user['type']}\n";
echo "- founder_groupid: {$user['founder_groupid']}\n";
