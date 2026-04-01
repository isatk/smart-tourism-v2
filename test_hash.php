<?php
// 直接测试user_hash函数
function user_hash($passwordinput, $salt) {
    $authkey = '04099aca43aff4b7'; // 从config获取的正确authkey
    $passwordinput = "{$passwordinput}-{$salt}-{$authkey}";
    return sha1($passwordinput);
}

// 测试数据
$password = 'admin123';
$salt = 'ce688349'; // admin的salt

// 计算哈希
$computed = user_hash($password, $salt);
$expected = 'f3696aa51a757aa1de9241d9de3a135fa3833e0d';

echo "测试 user_hash 函数:\n";
echo "输入: $password - $salt - 04099aca43aff4b7\n";
echo "计算结果: $computed\n";
echo "期望值: $expected\n";
echo "匹配: " . ($computed == $expected ? "✅ YES" : "❌ NO") . "\n";
