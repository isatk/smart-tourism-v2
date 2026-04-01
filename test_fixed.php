<?php
define('IN_IA', true);

echo "Test start\n";

// 连接数据库
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
echo "DB connected\n";

// 获取用户
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();
echo "User found: {$user['username']}, status: {$user['status']}\n";

// 读取配置
$config = include '/www/wwwroot/tourist/data/config.php';
echo "Config loaded, authkey: {$config['config']['setting']['authkey']}\n";

// 验证密码
$password = 'admin123';
$hash = sha1($password . '-' . $user['salt'] . '-' . $config['config']['setting']['authkey']);
echo "Computed hash: $hash\n";
echo "DB hash: {$user['password']}\n";
echo "Match: " . ($hash == $user['password'] ? '✅ YES' : '❌ NO') . "\n";

// 状态检查
echo "\nStatus check: ";
if ($user['status'] == 1) {
    echo "✅ Normal (1)\n";
} else {
    echo "❌ Status = {$user['status']}\n";
}

echo "\n=== Test complete ===\n";
