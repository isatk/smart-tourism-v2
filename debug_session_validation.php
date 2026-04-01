<?php
define('IN_SYS', true);
define('IA_ROOT', '/www/wwwroot/tourist');

$_SERVER['REMOTE_ADDR'] = '127.0.0.1';
$_SERVER['HTTP_USER_AGENT'] = 'Test';

require IA_ROOT . '/framework/bootstrap.inc.php';
require IA_ROOT . '/web/common/bootstrap.sys.inc.php';

echo "=== Debug Session Validation ===\n\n";

// Manually check the session
$session_cookie = $_GPC['__session'] ?? null;
echo "Session cookie: " . ($session_cookie ? substr($session_cookie, 0, 50) . '...' : 'NULL') . "\n\n";

if ($session_cookie) {
    $decoded = authcode($session_cookie);
    echo "Decoded session: " . ($decoded ?: 'EMPTY/FAILED') . "\n\n";
    
    if ($decoded) {
        $session = json_decode($decoded, true);
        echo "Session array: " . (is_array($session) ? 'YES' : 'NO') . "\n";
        if (is_array($session)) {
            echo "session[uid]: {$session['uid']}\n";
            echo "session[hash]: {$session['hash']}\n";
        }
    }
}

// Get user
echo "\nUser from user_single:\n";
$user = user_single(array('uid' => 1));
if (is_array($user)) {
    echo "user[uid]: {$user['uid']}\n";
    echo "user[hash]: {$user['hash']}\n";
} else {
    echo "user_single failed or returned non-array\n";
}

// Now check the comparison
echo "\n=== Comparison Test ===\n";
if (!empty($session) && !empty($user)) {
    echo "session[hash] === user[hash]: " . ($session['hash'] === $user['hash'] ? 'TRUE' : 'FALSE') . "\n";
    echo "session[hash] = '{$session['hash']}'\n";
    echo "user[hash] = '{$user['hash']}'\n";
}
