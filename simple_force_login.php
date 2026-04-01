<?php
/**
 * 简化版直接登录 - 直接操作数据库
 */
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// 获取admin用户
$result = $mysqli->query("SELECT * FROM ims_users WHERE username = 'admin'");
$user = $result->fetch_assoc();

if (!$user) {
    echo "用户不存在\n";
    exit;
}

echo "用户: {$user['username']}, uid: {$user['uid']}, status: {$user['status']}\n";

// 创建简单的session ID
$session_id = md5($user['uid'] . $user['password'] . time());
echo "Session ID: $session_id\n";

// 插入session记录 (如果表存在)
$sql = "INSERT INTO ims_core_session (sid, uid, CREATED, EXPIRES) 
        VALUES ('$session_id', {$user['uid']}, " . time() . ", " . (time() + 86400) . ")
        ON DUPLICATE KEY UPDATE uid={$user['uid']}, CREATED=" . time();

if ($mysqli->query($sql)) {
    echo "Session created successfully\n";
} else {
    echo "Session creation failed: " . $mysqli->error . "\n";
}

// 生成Cookie值 (模拟authcode)
$cookie_data = json_encode([
    'uid' => $user['uid'],
    'lastvisit' => $user['lastvisit'],
    'lastip' => $user['lastip'],
    'hash' => md5($user['password'] . $user['salt'])
]);

// 简单的编码 (类似authcode但简化)
$cookie = base64_encode($cookie_data);
echo "\nCookie值:\n";
echo $cookie . "\n";
