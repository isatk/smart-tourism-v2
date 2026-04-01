<?php
/**
 * 完整调试 - 模拟服务器端session验证
 */
error_reporting(0);

// 配置
$authkey = '04099aca43aff4b7';
$cookie_prefix = 'fc20b4fa_';

// 连接数据库
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 获取admin用户
$result = $mysqli->query("SELECT * FROM ims_users WHERE uid = 1");
$user = $result->fetch_assoc();

echo "=== 数据库用户信息 ===\n";
echo "uid: {$user['uid']}\n";
echo "username: {$user['username']}\n";
echo "password: {$user['password']}\n";
echo "salt: {$user['salt']}\n";
echo "hash (DB): " . ($user['hash'] ?? 'NULL') . "\n\n";

// 模拟 user_single() 中的 hash 计算
$user['hash'] = md5($user['password'] . $user['salt']);
echo "hash (计算): {$user['hash']}\n\n";

// authcode 函数
function authcode($string, $operation = 'DECODE', $key = '', $expiry = 0) {
    global $authkey;
    $ckey_length = 4;
    $key = md5($key != '' ? $key : $authkey);
    $keya = md5(substr($key, 0, 16));
    $keyb = md5(substr($key, 16, 16));
    $keyc = $ckey_length ? ($operation == 'DECODE' ? substr($string, 0, $ckey_length) : substr(md5(microtime()), -$ckey_length)) : '';
    $cryptkey = $keya . md5($keya . $keyc);
    $key_length = strlen($cryptkey);
    $string = $operation == 'DECODE' ? base64_decode(substr($string, $ckey_length)) : sprintf('%010d', $expiry ? $expiry + time() : 0) . substr(md5($string . $keyb), 0, 16) . $string;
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
        if ((substr($result, 0, 10) == 0 || substr($result, 0, 10) - time() > 0) && substr($result, 10, 16) == substr(md5(substr($result, 26) . $keyb), 0, 16)) {
            return substr($result, 26);
        }
        return '';
    }
    return $keyc . str_replace('=', '', base64_encode($result));
}

// 创建session
$session_data = [
    'uid' => $user['uid'],
    'lastvisit' => time(),
    'lastip' => '127.0.0.1',
    'hash' => $user['hash']
];

echo "=== Session数据 ===\n";
echo "原始: " . json_encode($session_data) . "\n\n";

$encoded = authcode(json_encode($session_data), 'ENCODE', $authkey);
echo "编码后: $encoded\n\n";

// 模拟服务器端验证
echo "=== 服务器端验证 ===\n";
$decoded = authcode($encoded, 'DECODE', $authkey);
echo "解码: " . ($decoded ?: '失败') . "\n";

if ($decoded) {
    $session = json_decode($decoded, true);
    echo "is_array(session): " . (is_array($session) ? '是' : '否') . "\n";
    
    if (is_array($session)) {
        echo "session[hash]: {$session['hash']}\n";
        echo "user[hash]: {$user['hash']}\n";
        echo "hash比较: " . ($session['hash'] === $user['hash'] ? '✅ 匹配!' : '❌ 不匹配') . "\n";
        echo "strict比较: " . (($session['hash'] === $user['hash']) ? '✅ === 是' : '❌ === 否') . "\n";
    }
}

echo "\n=== 完整Cookie字符串 ===\n";
echo "{$cookie_prefix}__session=$encoded\n";
