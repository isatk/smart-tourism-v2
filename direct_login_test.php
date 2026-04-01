<?php
// 直接调用微擎登录函数测试
error_reporting(0);
ini_set('display_errors', 0);

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test Agent';

define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';

echo "=== 直接测试登录 ===\n\n";

// 模拟登录参数
$username = 'admin';
$password = 'admin123';
$login_type = 'system';

// 获取用户
$record = user_single(array('username' => $username));

if (empty($record)) {
    echo "❌ 用户不存在\n";
    exit;
}

echo "1. 用户信息:\n";
echo "   - uid: {$record['uid']}\n";
echo "   - username: {$record['username']}\n";
echo "   - status: {$record['status']}\n";
echo "   - type: {$record['type']}\n";
echo "   - founder_groupid: {$record['founder_groupid']}\n\n";

// 验证密码
$hash = user_hash($password, $record['salt']);
echo "2. 密码验证:\n";
echo "   - 计算的哈希: $hash\n";
echo "   - 数据库哈希: {$record['password']}\n";
echo "   - 匹配: " . ($hash == $record['password'] ? "✅ 是" : "❌ 否") . "\n\n";

// 检查状态
echo "3. 状态检查:\n";
echo "   - 用户status: {$record['status']}\n";
echo "   - USER_STATUS_NORMAL: " . USER_STATUS_NORMAL . "\n";

if ($record['status'] == USER_STATUS_CHECK) {
    echo "   - 结果: ❌ 用户待审核\n";
} elseif ($record['status'] == USER_STATUS_BAN) {
    echo "   - 结果: ❌ 用户已封号\n";
} elseif ($record['status'] == USER_STATUS_NORMAL) {
    echo "   - 结果: ✅ 用户状态正常\n";
} else {
    echo "   - 结果: ❌ 状态未知: {$record['status']}\n";
}

echo "\n=== 测试完成 ===\n";
