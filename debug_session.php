<?php
/**
 * 微擎session调试 - 验证session创建和解析
 */
error_reporting(0);

// 配置
$authkey = '04099aca43aff4b7';
$cookie_prefix = 'fc20b4fa_';

// 连接到数据库
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 获取admin
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

echo "=== 用户信息 ===\n";
echo "uid: {$user['uid']}\n";
echo "username: {$user['username']}\n";
echo "password: {$user['password']}\n";
echo "salt: {$user['salt']}\n";
echo "status: {$user['status']}\n\n";

// 计算期望的hash
$expected_hash = md5($user['password'] . $user['salt']);
echo "期望的hash (md5(password+salt)): $expected_hash\n\n";

// authcode函数 (从微擎复制)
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

// 创建session数据
$session_data = array(
    'uid' => $user['uid'],
    'lastvisit' => time(),
    'lastip' => '127.0.0.1',
    'hash' => $expected_hash
);

echo "=== Session数据 ===\n";
echo "原始数据: " . json_encode($session_data) . "\n\n";

// 编码session
$encoded = authcode(json_encode($session_data), 'ENCODE', $authkey);
echo "编码后会话: $encoded\n\n";

// 尝试解码验证
echo "=== 解码验证 ===\n";
$decoded = authcode($encoded, 'DECODE', $authkey);
echo "解码结果: " . ($decoded ? $decoded : '空/失败') . "\n";

if ($decoded) {
    $decoded_data = json_decode($decoded, true);
    if ($decoded_data) {
        echo "解码后的hash: {$decoded_data['hash']}\n";
        echo "期望的hash: $expected_hash\n";
        echo "Hash匹配: " . ($decoded_data['hash'] == $expected_hash ? "✅ 是" : "❌ 否") . "\n";
    }
}

echo "\n=== 完整Cookie字符串 ===\n";
echo "{$cookie_prefix}__session=$encoded\n";
