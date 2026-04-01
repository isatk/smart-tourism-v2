<?php
/**
 * 微擎后台直接登录脚本
 * 绕过 checksubmit 验证
 * 
 * 使用方式: http://192.168.1.5/direct_login.php?username=admin&password=admin123
 */

error_reporting(0);
ini_set('display_errors', 0);

// 配置
$authkey = '04099aca43aff4b7';
$cookie_prefix = 'fc20b4fa_';

// 获取参数
$username = isset($_GET['username']) ? $_GET['username'] : '';
$password = isset($_GET['password']) ? $_GET['password'] : '';

if (empty($username) || empty($password)) {
    echo "请提供用户名和密码参数\n";
    echo "格式: direct_login.php?username=用户名&password=密码\n";
    exit;
}

// 连接数据库
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
if ($mysqli->connect_error) {
    die("数据库连接失败: " . $mysqli->connect_error);
}

// 获取用户
$stmt = $mysqli->prepare("SELECT * FROM ims_users WHERE username = ?");
$stmt->bind_param('s', $username);
$stmt->execute();
$result = $stmt->get_result();
$user = $result->fetch_assoc();

if (!$user) {
    die("用户不存在");
}

// 验证密码
$hash = sha1($password . '-' . $user['salt'] . '-' . $authkey);
if ($hash !== $user['password']) {
    die("密码错误");
}

// 验证状态
if ($user['status'] != 1) {
    die("用户状态异常 (status={$user['status']})");
}

// authcode 编码函数
function authcode_encode($string, $key = '') {
    global $authkey;
    $key = md5($key ?: $authkey);
    $keya = md5(substr($key, 0, 16));
    $keyb = md5(substr($key, 16, 16));
    $keyc = substr(md5(microtime()), -4);
    
    $cryptkey = $keya . md5($keya . $keyc);
    $key_length = strlen($cryptkey);
    
    $string = sprintf('%010d', 0) . substr(md5($string . $keyb), 0, 16) . $string;
    $string_length = strlen($string);
    
    $result = '';
    $box = range(0, 255);
    $rndkey = array();
    
    for ($i = 0; $i <= 255; $i++) {
        $rndkey[$i] = ord($cryptkey[$i % $key_length]);
    }
    
    for ($j = $i = 0; $i < 256; $i++) {
        $j = ($j + $box[$i] + $rndkey[$i]) % 256;
        $tmp = $box[$i];
        $box[$i] = $box[$j];
        $box[$j] = $tmp;
    }
    
    for ($a = $j = $i = 0; $i < $string_length; $i++) {
        $a = ($a + 1) % 256;
        $j = ($j + $box[$a]) % 256;
        $tmp = $box[$a];
        $box[$a] = $box[$j];
        $box[$j] = $tmp;
        $result .= chr(ord($string[$i]) ^ ($box[($box[$a] + $box[$j]) % 256]));
    }
    
    return $keyc . str_replace('=', '', base64_encode($result));
}

// 创建会话数据
$cookie_data = json_encode([
    'uid' => $user['uid'],
    'lastvisit' => time(),
    'lastip' => '127.0.0.1',
    'hash' => md5($user['password'] . $user['salt'])
]);

// 编码会话
$session = authcode_encode($cookie_data, $authkey);

// 设置Cookie
$cookie_name = $cookie_prefix . '__session';
$cookie_value = $session;
$expire = time() + 7 * 86400; // 7天

setcookie($cookie_name, $cookie_value, $expire, '/', '', false, true);

// 同时设置 __uniacid 和 __uid
setcookie($cookie_prefix . '__uniacid', '1', $expire, '/', '', false, true);
setcookie($cookie_prefix . '__uid', (string)$user['uid'], $expire, '/', '', false, true);

echo "登录成功！\n";
echo "用户名: {$user['username']}\n";
echo "UID: {$user['uid']}\n";
echo "Cookie: {$cookie_name}={$session}\n";
echo "\n正在跳转...\n";
echo "<script>setTimeout(function(){ window.location.href = 'http://192.168.1.5/web/'; }, 2000);</script>";
