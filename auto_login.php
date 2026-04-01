<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';
$authkey = '04099aca43aff4b7';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // Get user
    $stmt = $pdo->prepare("SELECT * FROM ims_users WHERE uid = 1");
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$user) {
        die("用户不存在");
    }
    
    // Calculate hash
    $hash = md5($user['password'] . $user['salt']);
    
    // Authcode encode
    function authcode($string, $operation = 'ENCODE', $key = '') {
        global $authkey;
        $ckey_length = 4;
        $key = md5($key ?: $authkey);
        $keya = md5(substr($key, 0, 16));
        $keyb = md5(substr($key, 16, 16));
        $keyc = $ckey_length ? ($operation == 'DECODE' ? substr($string, 0, $ckey_length) : substr(md5(microtime()), -$ckey_length)) : '';
        $cryptkey = $keya . md5($keya . $keyc);
        $key_length = strlen($cryptkey);
        $string = $operation == 'DECODE' ? base64_decode(substr($string, $ckey_length)) : sprintf('%010d', 0) . substr(md5($string . $keyb), 0, 16) . $string;
        $string_length = strlen($string);
        $result = '';
        $box = range(0, 255);
        $rndkey = array();
        for ($i = 0; $i <= 255; $i++) $rndkey[$i] = ord($cryptkey[$i % $key_length]);
        for ($j = $i = 0; $i < 256; $i++) {
            $j = ($j + $box[$i] + $rndkey[$i]) % 256;
            $tmp = $box[$i]; $box[$i] = $box[$j]; $box[$j] = $tmp;
        }
        for ($a = $j = $i = 0; $i < $string_length; $i++) {
            $a = ($a + 1) % 256;
            $j = ($j + $box[$a]) % 256;
            $tmp = $box[$a]; $box[$a] = $box[$j]; $box[$j] = $tmp;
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
    
    // Create session
    $session_data = [
        'uid' => 1,
        'lastvisit' => time(),
        'lastip' => '127.0.0.1',
        'hash' => $hash
    ];
    
    $session = authcode(json_encode($session_data), 'ENCODE', $authkey);
    $cookie_prefix = 'fc20b4fa_';
    
} catch (Exception $e) {
    die("Error: " . $e->getMessage());
}
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>登录中...</title>
</head>
<body>
    <h2>正在设置登录状态...</h2>
    <p>用户: admin</p>
    <p>UID: 1</p>
    
    <script>
        // Set cookies
        var cookies = [
            'fc20b4fa___session=<?php echo $session; ?>',
            'fc20b4fa___uniacid=1',
            'fc20b4fa___uid=1'
        ];
        
        cookies.forEach(function(cookie) {
            var parts = cookie.split('=');
            document.cookie = cookie + '; path=/; expires=<?php echo gmdate('D, d M Y H:i:s', time() + 86400 * 7); ?> GMT';
            console.log('Set: ' + parts[0]);
        });
        
        // Redirect after short delay
        setTimeout(function() {
            window.location.href = 'http://192.168.1.5/web/';
        }, 1500);
    </script>
    
    <p>请稍候，正在跳转...</p>
</body>
</html>
