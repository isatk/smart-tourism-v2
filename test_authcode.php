<?php
/**
 * 使用微擎框架生成正确的authcode
 */
error_reporting(0);
ini_set('display_errors', 0);

// 加载微擎核心文件
require '/www/wwwroot/tourist/framework/version.php';
require '/www/wwwroot/tourist/framework/const.inc.php';

// 设置必要的全局变量
$_W['config'] = array(
    'setting' => array(
        'authkey' => '04099aca43aff4b7'
    )
);

// 加载authcode函数
require '/www/wwwroot/tourist/framework/function/authcode.func.php';

// 测试authcode
$test = authcode('test_string', 'ENCODE');
echo "Test authcode: $test\n";

// 如果成功，生成登录cookie
$user = array(
    'uid' => 1,
    'lastvisit' => time(),
    'lastip' => '127.0.0.1',
    'hash' => md5('f3696aa51a757aa1de9241d9de3a135fa3833e0d' . 'ce688349')
);

$cookie = authcode(json_encode($user), 'ENCODE');
echo "Login cookie: $cookie\n";
