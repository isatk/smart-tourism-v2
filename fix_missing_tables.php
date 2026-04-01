<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "Connected!<br>";
    
    // Check if profile exists
    $stmt = $pdo->prepare("SELECT * FROM `ims_users_profile` WHERE uid = ?");
    $stmt->execute([1]);
    $profile = $stmt->fetch();
    
    if ($profile) {
        echo "Profile exists for uid=1<br>";
    } else {
        echo "Profile does NOT exist for uid=1, creating...<br>";
        $sql = "INSERT INTO `ims_users_profile` (uid, avatar) VALUES (1, '')";
        $pdo->exec($sql);
        echo "Profile created!<br>";
    }
    
    // Also check and create ims_core_cache if needed
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_core_cache'");
    $cache_exists = $stmt->fetch();
    if (!$cache_exists) {
        echo "Creating ims_core_cache table...<br>";
        $pdo->exec("CREATE TABLE `ims_core_cache` (
          `key` varchar(100) NOT NULL DEFAULT '',
          `value` text,
          PRIMARY KEY (`key`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8");
        echo "ims_core_cache created!<br>";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
