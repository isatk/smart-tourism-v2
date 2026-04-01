<?php
/**
 * 直接设置登录Cookie - 绕过登录表单验证
 */
error_reporting(0);
ini_set('display_errors', 0);

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';

define('IA_ROOT', '/www/wwwroot/tourist');
require IA_ROOT . '/framework/bootstrap.inc.php';

echo "=== 直接设置登录会话 ===\n\n";

// 要登录的用户
$username = 'admin';

echo "1. 获取用户信息...\n";
$record = user_single(array('username' => $username));

if (empty($record)) {
    echo "❌ 用户不存在\n";
    exit;
}

echo "   - uid: {$record['uid']}\n";
echo "   - username: {$record['username']}\n";
echo "   - status: {$record['status']}\n\n";

// 检查状态
if ($record['status'] != USER_STATUS_NORMAL) {
    echo "❌ 用户状态异常 (status={$record['status']})\n";
    exit;
}

echo "2. 验证密码...\n";
$password = 'admin123';
$hash = user_hash($password, $record['salt']);

if ($hash != $record['password']) {
    echo "❌ 密码不匹配\n";
    exit;
}
echo "   ✅ 密码验证通过\n\n";

echo "3. 创建登录会话...\n";

// 创建cookie数据
$cookie = array();
$cookie['uid'] = $record['uid'];
$cookie['lastvisit'] = $record['lastvisit'];
$cookie['lastip'] = $record['lastip'];
$cookie['hash'] = md5($record['password'] . $record['salt']);

// 使用authcode编码
$session = authcode(json_encode($cookie), 'encode');

echo "   Session: " . substr($session, 0, 50) . "...\n\n";

echo "4. 输出可用的Cookie...\n";
echo "   Cookie名称: __session_{$record['uid']}\n";
echo "   Cookie值: $session\n\n";

echo "5. 要设置此Cookie，请在浏览器控制台执行:\n";
echo "   document.cookie = '__session=' + '$session' + '; path=/; domain=192.168.1.5'\n\n";

// 或者直接生成可直接使用的HTML
echo "6. 或者访问此URL直接登录:\n";
$login_url = "http://192.168.1.5/web/index.php?c=session&a=set&cookie=" . urlencode($session);
echo "   $login_url\n\n";

// 创建会话表记录
echo "7. 创建会话记录...\n";
$session_id = md5($session);
$session_data = array(
    'sid' => $session_id,
    'uid' => $record['uid'],
    'username' => $record['username'],
    'CREATED' => time(),
    'EXPIRES' => time() + 86400,
    'DATA' => '',
);
pdo_insert('ims_core_session', $session_data);

echo "   ✅ 会话已创建\n";
echo "   Session ID: $session_id\n\n";

echo "=== 完成 ===\n";
echo "\n现在可以访问:\n";
echo "http://192.168.1.5/web/\n";
