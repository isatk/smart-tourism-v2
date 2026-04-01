<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "Connected!<br>";
    
    // Create ims_users_profile
    $pdo->exec("CREATE TABLE IF NOT EXISTS `ims_users_profile` (
      `uid` int(10) unsigned NOT NULL DEFAULT '0',
      `avatar` varchar(255) NOT NULL DEFAULT '',
      `nickname` varchar(50) NOT NULL DEFAULT '',
      `realname` varchar(50) NOT NULL DEFAULT '',
      `realname_checked` tinyint(1) NOT NULL DEFAULT '0',
      `mobile` varchar(20) NOT NULL DEFAULT '',
      `mobile_checked` tinyint(1) NOT NULL DEFAULT '0',
      `email` varchar(50) NOT NULL DEFAULT '',
      `email_checked` tinyint(1) NOT NULL DEFAULT '0',
      `credit1` decimal(10,2) NOT NULL DEFAULT '0.00',
      `credit2` decimal(10,2) NOT NULL DEFAULT '0.00',
      `credit3` decimal(10,2) NOT NULL DEFAULT '0.00',
      `credit4` decimal(10,2) NOT NULL DEFAULT '0.00',
      `credit5` decimal(10,2) NOT NULL DEFAULT '0.00',
      `credit6` decimal(10,2) NOT NULL DEFAULT '0.00',
      `birthyear` year(4) DEFAULT NULL,
      `birthmonth` tinyint(3) DEFAULT NULL,
      `birthday` tinyint(3) DEFAULT NULL,
      `bio` varchar(255) NOT NULL DEFAULT '',
      `address` varchar(255) NOT NULL DEFAULT '',
      `zipcode` varchar(10) NOT NULL DEFAULT '',
      `province` varchar(30) NOT NULL DEFAULT '',
      `city` varchar(30) NOT NULL DEFAULT '',
      `district` varchar(30) NOT NULL DEFAULT '',
      PRIMARY KEY (`uid`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8");
    echo "ims_users_profile created!<br>";
    
    // Insert profile for uid=1
    $pdo->exec("INSERT IGNORE INTO `ims_users_profile` (uid, avatar) VALUES (1, '')");
    echo "Profile for uid=1 created/updated!<br>";
    
    // Create ims_core_cache if not exists
    $pdo->exec("CREATE TABLE IF NOT EXISTS `ims_core_cache` (
      `key` varchar(100) NOT NULL DEFAULT '',
      `value` text,
      PRIMARY KEY (`key`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8");
    echo "ims_core_cache created!<br>";
    
    echo "All done!";
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
