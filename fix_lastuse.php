<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // Check if users_lastuse table exists
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_users_lastuse'");
    $exists = $stmt->fetch();
    
    if (!$exists) {
        echo "Creating ims_users_lastuse table...<br>";
        $pdo->exec("CREATE TABLE `ims_users_lastuse` (
          `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
          `uid` int(10) unsigned NOT NULL DEFAULT '0',
          `uniacid` int(10) unsigned NOT NULL DEFAULT '0',
          `type` varchar(50) NOT NULL DEFAULT '',
          PRIMARY KEY (`id`),
          KEY `idx_user_type` (`uid`,`type`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8");
        echo "Table created!<br>";
    }
    
    // Insert or update lastuse record for user 1
    echo "Setting default account for user 1...<br>";
    $stmt = $pdo->prepare("DELETE FROM `ims_users_lastuse` WHERE uid = 1 AND type = 'account_display'");
    $stmt->execute();
    
    $stmt = $pdo->prepare("INSERT INTO `ims_users_lastuse` (uid, uniacid, type) VALUES (1, 1, 'account_display')");
    $stmt->execute();
    echo "Done!<br>";
    
    // Verify
    $stmt = $pdo->prepare("SELECT * FROM `ims_users_lastuse` WHERE uid = 1");
    $stmt->execute();
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    echo "Current lastuse records:<br>";
    print_r($rows);
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
