<?php
/**
 * 纯PHP实现登录 - 不依赖微擎框架
 */
error_reporting(0);

// 配置
$db_host = '127.0.0.1';
$db_user = 'root';
$db_pass = 'Tourist2024!';
$db_name = 'weiqing';
$authkey = '04099aca43aff4b7';
$cookie_prefix = 'fc20b4fa_';

// authcode函数
function authcode($string, $operation = 'DECODE', $key = '', $expiry = 0) {
    $ckey_length = 4;
    $key = md5($key ? $key : '04099aca43aff4b7');
    $keya = md5(substr($key, 0, 16));
    $keyb = md5(substr($key, 16, 16));
    $keyc = $ckey_length ? ($operation == 'DECODE' ? substr($string, 0, $ckey_length): substr(md5(microtime()), -$ckey_length)) : '';
    $cryptkey = $keya . md5($keya . $keyc);
    $key_length = strlen($cryptkey);
    $string = $operation == 'DECODE' ? base64_decode(substr($string, $ckey_length)) : sprintf('%010d', $expiry ? $expiry + time() : 0).substr(md5($string . $keyb), 0, 16).$string;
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
    if ($operation == 'DECODE') {
        if ((substr($result, 0, 10) == 0 || substr($result, 0, 10) - time() > 0) && substr($result, 10, 16) == substr(md5(substr($result, 26).$keyb), 0, 16)) {
            return substr($result, 26);
        }
        return '';
    }
    return $keyc.str_replace('=', '', base64_encode($result));
}

// 连接到数据库
$mysqli = new mysqli($db_host, $db_user, $db_pass, $db_name);
if ($mysqli->connect_error) {
    die("连接失败: " . $mysqli->connect_error);
}

// 获取admin用户
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

if (!$user) {
    die("用户不存在");
}

echo "用户: {$user['username']}, uid: {$user['uid']}, status: {$user['status']}\n";

// 验证密码 (admin123)
$password = 'admin123';
$hash = sha1($password . '-' . $user['salt'] . '-' . $authkey);

if ($hash != $user['password']) {
    echo "密码不匹配!\n";
    echo "计算: $hash\n";
    echo "存储: {$user['password']}\n";
    exit;
}

echo "密码验证通过\n";

// 创建会话数据
$cookie = array(
    'uid' => $user['uid'],
    'lastvisit' => time(),
    'lastip' => '127.0.0.1',
    'hash' => md5($user['password'] . $user['salt'])
);

// 编码
$session = authcode(json_encode($cookie), 'ENCODE', $authkey);

echo "会话Cookie: $session\n";

// 输出HTML和JavaScript来设置cookie并重定向
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>登录中...</title>
</head>
<body>
    <h2>正在设置登录状态...</h2>
    <p>用户名: <?php echo $user['username']; ?></p>
    <p>UID: <?php echo $user['uid']; ?></p>
    <p>Cookie: <span id="cookie"></span></p>
    <script>
        // 设置Cookie
        var cookie_name = '<?php echo $cookie_prefix; ?>__session';
        var cookie_value = '<?php echo $session; ?>';
        document.cookie = cookie_name + '=' + cookie_value + '; path=/; expires=<?php echo gmdate('D, d M Y H:i:s', time() + 7*86400); ?> GMT';
        document.getElementById('cookie').textContent = cookie_name + '=' + cookie_value;
        
        // 延迟跳转
        setTimeout(function() {
            window.location.href = 'http://192.168.1.5/web/index.php?c=home&a=welcome';
        }, 2000);
    </script>
</body>
</html>
