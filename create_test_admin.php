<?php
// 创建新的测试管理员账号
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');

// 微擎密码算法
$password = 'test123';
$salt = bin2hex(random_bytes(4));
$authkey = '04099aca43aff4b7';
$hash = sha1($password . '-' . $salt . '-' . $authkey);

echo "Creating test admin account...\n";
echo "Password: $password\n";
echo "Salt: $salt\n";
echo "Hash: $hash\n";

// 插入新用户
$sql = "INSERT INTO ims_users (username, password, salt, status, type, joindate) 
        VALUES ('testadmin', '$hash', '$salt', 1, 1, " . time() . ")";

if ($mysqli->query($sql)) {
    echo "\n[OK] Test admin account created!\n";
    echo "Username: testadmin\n";
    echo "Password: test123\n";
    echo "Type: 1 (probably admin)\n";
} else {
    echo "\n[ERROR] " . $mysqli->error . "\n";
}

// 验证
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'testadmin'");
if ($row = $result->fetch_assoc()) {
    echo "\nUser created:\n";
    echo "- UID: {$row['uid']}\n";
    echo "- Username: {$row['username']}\n";
    echo "- Status: {$row['status']}\n";
    echo "- Type: {$row['type']}\n";
}
