<?php
/**
 * 获取正确的登录Cookie - 使用微擎的authcode编码
 */
error_reporting(0);

// 引入微擎框架
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';

// 获取admin
$user = user_single(array('username' => 'admin'));
if (!$user) {
    die("用户不存在");
}

echo "用户: {$user['username']}, uid: {$user['uid']}\n";

// 创建会话数据 - 和登录代码完全一样
$cookie = array();
$cookie['uid'] = $user['uid'];
$cookie['lastvisit'] = $user['lastvisit'];
$cookie['lastip'] = $user['lastip'];
$cookie['hash'] = md5($user['password'] . $user['salt']);

echo "Cookie数据:\n";
print_r($cookie);

// 使用authcode编码
$session = authcode(json_encode($cookie), 'encode');

echo "\n编码后会话:\n";
echo $session . "\n";

echo "\n完整Cookie:\n";
echo "__session=$session\n";
