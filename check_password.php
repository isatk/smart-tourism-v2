<?php
// 使用微擎框架验证密码
require '/www/wwwroot/tourist/framework/bootstrap.inc.php';

// 获取admin用户
$user = pdo_get('users', array('uid' => 1));
echo "Current admin user:\n";
print_r($user);

// 测试密码
$test_password = 'admin123';
$salt = $user['salt'];
$hash = md5(md5($test_password) . $salt);
echo "\nTest hash for 'admin123': $hash\n";
echo "Stored hash: " . $user['password'] . "\n";
echo "Match: " . ($hash == $user['password'] ? 'YES' : 'NO') . "\n";
