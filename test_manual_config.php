<?php
define('IN_IA', true);

// 直接读取文件内容然后执行
$config = array();
$config['db']['master']['host'] = '127.0.0.1';
$config['db']['master']['username'] = 'root';
$config['db']['master']['password'] = 'Tourist2024!';
$config['db']['master']['port'] = '3306';
$config['db']['master']['database'] = 'weiqing';
$config['db']['master']['charset'] = 'utf8';
$config['db']['master']['pconnect'] = 0;
$config['db']['master']['tablepre'] = 'ims_';
$config['setting']['authkey'] = '04099aca43aff4b7';

echo "Manual config loaded\n";
echo "Authkey: {$config['setting']['authkey']}\n\n";

// 获取用户
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

echo "User: {$user['username']}, status: {$user['status']}\n";
echo "Salt: {$user['salt']}\n";
echo "Password: {$user['password']}\n\n";

// 验证密码
$password = 'admin123';
$hash = sha1($password . '-' . $user['salt'] . '-' . $config['setting']['authkey']);
echo "Computed hash: $hash\n";
echo "DB hash: {$user['password']}\n";
echo "Match: " . ($hash == $user['password'] ? '✅ YES' : '❌ NO') . "\n";
