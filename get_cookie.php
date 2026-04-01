<?php
/**
 * 获取登录Cookie - 不跳转
 */
error_reporting(0);

// 数据库连接
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 获取admin
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

if (!$user) {
    die("用户不存在");
}

// 创建会话数据
$cookie_data = json_encode([
    'uid' => $user['uid'],
    'lastvisit' => $user['lastvisit'],
    'lastip' => $user['lastip'],
    'hash' => md5($user['password'] . $user['salt'])
]);

// 简单的编码
$session = base64_encode($cookie_data);

// 输出简单的文本信息
header('Content-Type: text/plain; charset=utf-8');
echo "Cookie信息:\n";
echo "名称: fc20b4fa_auth\n";
echo "值: $session\n";
echo "\n";
echo "完整Cookie字符串:\n";
echo "fc20b4fa_auth=$session\n";
