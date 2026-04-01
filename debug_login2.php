<?php
// 模拟微擎登录流程进行调试
error_reporting(E_ALL & ~E_DEPRECATED & ~E_WARNING);
ini_set('display_errors', 1);

// 设置必要的环境变量
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test Agent';

require '/www/wwwroot/tourist/framework/bootstrap.inc.php';

echo "=== 微擎登录调试 ===\n\n";

// 1. 检查系统设置
echo "1. 检查系统设置\n";
$setting = cache_load('systemsetting');
echo "System setting: ";
var_dump($setting);

// 2. 检查用户
echo "\n2. 检查用户 'admin'\n";
$user = user_single(array('username' => 'admin'));
if (empty($user)) {
    echo "用户不存在!\n";
    exit;
}
echo "用户信息:\n";
echo "- uid: {$user['uid']}\n";
echo "- username: {$user['username']}\n";
echo "- status: {$user['status']}\n";
echo "- type: {$user['type']}\n";
echo "- founder_groupid: {$user['founder_groupid']}\n";

// 3. 测试密码验证
echo "\n3. 测试密码验证\n";
$password = 'admin123';
$verify = user_hash($password, $user['salt']);
echo "输入密码: $password\n";
echo "计算的哈希: $verify\n";
echo "数据库哈希: {$user['password']}\n";
echo "验证结果: " . ($verify == $user['password'] ? '✅ 匹配' : '❌ 不匹配') . "\n";

// 4. 检查状态常量
echo "\n4. 状态常量\n";
echo "USER_STATUS_NORMAL: " . USER_STATUS_NORMAL . "\n";
echo "USER_STATUS_CHECK: " . USER_STATUS_CHECK . "\n";
echo "USER_STATUS_BAN: " . USER_STATUS_BAN . "\n";

// 5. 模拟登录检查
echo "\n5. 模拟登录检查\n";
if ($user['status'] == USER_STATUS_CHECK) {
    echo "❌ 用户待审核\n";
} elseif ($user['status'] == USER_STATUS_BAN) {
    echo "❌ 用户已封号\n";
} elseif ($user['status'] == USER_STATUS_NORMAL) {
    echo "✅ 用户状态正常\n";
} else {
    echo "❌ 用户状态异常: {$user['status']}\n";
}

echo "\n=== 调试结束 ===\n";
