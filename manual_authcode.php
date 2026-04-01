<?php
/**
 * 手动实现微擎authcode编码
 */

// authcode函数的实现
function authcode($string, $operation = 'DECODE', $key = '', $expiry = 0) {
    // 使用默认的authkey
    if (empty($key)) {
        $key = '04099aca43aff4b7';
    }
    
    $ckey_length = 4;
    $key = md5($key);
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
        } else {
            return '';
        }
    } else {
        return $keyc.str_replace('=', '', base64_encode($result));
    }
}

// 连接到数据库获取用户信息
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 获取admin
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

if (!$user) {
    die("用户不存在");
}

echo "用户: {$user['username']}, uid: {$user['uid']}\n\n";

// 创建会话数据 - 和登录代码完全一样
$cookie = array();
$cookie['uid'] = $user['uid'];
$cookie['lastvisit'] = $user['lastvisit'];
$cookie['lastip'] = $user['lastip'];
$cookie['hash'] = md5($user['password'] . $user['salt']);

echo "Cookie原始数据:\n";
echo json_encode($cookie) . "\n\n";

// 使用authcode编码
$session = authcode(json_encode($cookie), 'ENCODE');

echo "编码后会话:\n";
echo $session . "\n\n";

// 输出完整的Cookie信息
echo "完整Cookie字符串:\n";
echo "__session=" . $session . "\n\n";

// 也输出base64版本（如果authcode失败）
echo "备选 (Base64):\n";
echo "__session=" . base64_encode(json_encode($cookie)) . "\n";
