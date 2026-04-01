<?php
/**
 * 直接设置登录Cookie并重定向
 */

// 引入微擎核心
$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';

// 获取用户
$user = user_single(array('username' => 'admin'));
if (empty($user)) {
    die("用户不存在");
}

echo "用户: {$user['username']}, uid: {$user['uid']}\n";

// 创建会话数据
$cookie = array();
$cookie['uid'] = $user['uid'];
$cookie['lastvisit'] = $user['lastvisit'];
$cookie['lastip'] = CLIENT_IP;
$cookie['hash'] = md5($user['password'] . $user['salt']);

// 编码
$session = authcode(json_encode($cookie), 'encode');

echo "会话: $session\n";

// 设置Cookie - 使用正确的函数
$expire = 7 * 86400; // 7天
isetcookie('__session', $session, $expire, true);

echo "Cookie已设置\n";

// 重定向到后台
header("Location: ./index.php?c=home&a=welcome");
exit;
