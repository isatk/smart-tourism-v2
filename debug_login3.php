<?php
// 简化的登录调试 - 不加载完整框架
error_reporting(E_ALL & ~E_DEPRECATED & ~E_WARNING);

$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');

echo "=== 登录调试 ===\n\n";

// 1. 获取admin用户
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

if (empty($user)) {
    echo "❌ 用户不存在\n";
    exit;
}

echo "1. 用户信息:\n";
echo "   - uid: {$user['uid']}\n";
echo "   - username: {$user['username']}\n";
echo "   - status: {$user['status']}\n";
echo "   - type: {$user['type']}\n";
echo "   - founder_groupid: {$user['founder_groupid']}\n";
echo "   - password: {$user['password']}\n";
echo "   - salt: {$user['salt']}\n\n";

// 2. 常量定义 (从微擎源码)
define('USER_STATUS_NORMAL', 1);
define('USER_STATUS_CHECK', 2);
define('USER_STATUS_BAN', 0);
define('USER_STATUS_OUT', -1);

// 3. authkey (从配置获取)
$config = include '/www/wwwroot/tourist/data/config.php';
$authkey = $config['config']['authkey'];
echo "2. Authkey: $authkey\n\n";

// 4. 验证密码
$password = 'admin123';
$computed_hash = sha1($password . '-' . $user['salt'] . '-' . $authkey);

echo "3. 密码验证:\n";
echo "   - 输入密码: $password\n";
echo "   - 计算哈希: $computed_hash\n";
echo "   - 数据库哈希: {$user['password']}\n";
echo "   - 结果: " . ($computed_hash == $user['password'] ? '✅ 匹配' : '❌ 不匹配') . "\n\n";

// 5. 状态检查
echo "4. 状态检查:\n";
echo "   - 用户status: {$user['status']}\n";
echo "   - USER_STATUS_NORMAL: " . USER_STATUS_NORMAL . "\n";

if ($user['status'] == USER_STATUS_CHECK) {
    echo "   - 结果: ❌ 用户待审核\n";
} elseif ($user['status'] == USER_STATUS_BAN) {
    echo "   - 结果: ❌ 用户已封号\n";
} elseif ($user['status'] == USER_STATUS_NORMAL) {
    echo "   - 结果: ✅ 用户状态正常\n";
} else {
    echo "   - 结果: ❌ 状态未知: {$user['status']}\n";
}

echo "\n=== 调试完成 ===\n";
