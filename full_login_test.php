<?php
// 完整模拟登录验证流程
error_reporting(0);
ini_set('display_errors', 0);

// 1. 加载配置
define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';

echo "=== 完整登录验证 ===\n\n";

// 2. 获取表单数据
$username = 'newadmin';
$password = 'admin123';

echo "1. 表单数据:\n";
echo "   - username: $username\n";
echo "   - password: $password\n\n";

// 3. 获取用户记录
echo "2. 获取用户记录:\n";
$record = user_single(array('username' => $username));

if (empty($record)) {
    echo "   ❌ 用户不存在\n";
    exit;
}
echo "   - uid: {$record['uid']}\n";
echo "   - username: {$record['username']}\n";
echo "   - status: {$record['status']}\n";
echo "   - type: {$record['type']}\n\n";

// 4. 验证密码
echo "3. 密码验证:\n";
$hash = user_hash($password, $record['salt']);
echo "   - 计算的哈希: $hash\n";
echo "   - 数据库哈希: {$record['password']}\n";
$password_match = ($hash == $record['password']);
echo "   - 匹配: " . ($password_match ? "✅ 是" : "❌ 否") . "\n\n";

// 5. 状态检查
echo "4. 状态检查:\n";
echo "   - 用户status: {$record['status']}\n";
echo "   - USER_STATUS_NORMAL: " . USER_STATUS_NORMAL . "\n";

$status_ok = ($record['status'] == USER_STATUS_NORMAL);
echo "   - 状态正常: " . ($status_ok ? "✅ 是" : "❌ 否") . "\n\n";

// 6. 总结
echo "5. 验证结果:\n";
if ($password_match && $status_ok) {
    echo "   ✅ 所有验证通过!\n";
    echo "   应该可以登录成功。\n";
} else {
    echo "   ❌ 验证失败:\n";
    if (!$password_match) echo "      - 密码不匹配\n";
    if (!$status_ok) echo "      - 状态异常\n";
}

echo "\n=== 完成 ===\n";
