<?php
// 直接加载authcode函数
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

// 连接数据库获取admin用户
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

// 创建会话数据
$cookie = array(
    'uid' => $user['uid'],
    'lastvisit' => $user['lastvisit'],
    'lastip' => $user['lastip'],
    'hash' => md5($user['password'] . $user['salt'])
);

// 编码
$session = authcode(json_encode($cookie), 'ENCODE');

echo "用户: {$user['username']}, uid: {$user['uid']}\n";
echo "会话Cookie:\n";
echo $session . "\n";
echo "\n完整Cookie字符串:\n";
echo "__session=" . $session . "\n";
