<?php
// 通过框架调试登录
error_reporting(E_ALL & ~E_DEPRECATED & ~E_WARNING);
ini_set('display_errors', 1);

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test Agent';

define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';

echo "=== 框架调试 ===\n\n";

// 检查$_W['config']
echo "1. \$_W['config'] keys: ";
echo implode(', ', array_keys($_W['config'])) . "\n";

echo "2. Authkey: " . $_W['config']['setting']['authkey'] . "\n\n";

// 获取用户
echo "3. 获取用户 'admin'\n";
$user = user_single(array('username' => 'admin'));

if (empty($user)) {
    echo "   ❌ 用户不存在\n";
    exit;
}
echo "   用户信息:\n";
echo "   - uid: {$user['uid']}\n";
echo "   - username: {$user['username']}\n";
echo "   - status: {$user['status']}\n";
echo "   - type: {$user['type']}\n\n";

// 测试密码
$password = 'admin123';
$computed_hash = user_hash($password, $user['salt']);

echo "4. 密码验证:\n";
echo "   - 输入密码: $password\n";
echo "   - 用户salt: {$user['salt']}\n";
echo "   - 计算的哈希: $computed_hash\n";
echo "   - 数据库哈希: {$user['password']}\n";
echo "   - 匹配: " . ($computed_hash == $user['password'] ? '✅ 是' : '❌ 否') . "\n\n";

// 检查状态
echo "5. 状态检查:\n";
echo "   - 用户status: {$user['status']}\n";
echo "   - USER_STATUS_NORMAL: " . USER_STATUS_NORMAL . "\n";

if ($user['status'] == USER_STATUS_CHECK) {
    echo "   - 结果: ❌ 用户待审核\n";
} elseif ($user['status'] == USER_STATUS_BAN) {
    echo "   - 结果: ❌ 用户已封号\n";
} elseif ($user['status'] == USER_STATUS_NORMAL) {
    echo "   - 结果: ✅ 用户状态正常\n";
} else {
    echo "   - 结果: ❌ 状态未知\n";
}

echo "\n=== 调试完成 ===\n";
