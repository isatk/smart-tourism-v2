<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// Check ims_users table for uid=1
$result = $mysqli->query("SELECT * FROM ims_users WHERE uid = 1");
$user = $result->fetch_assoc();
echo "ims_users (uid=1):\n";
foreach ($user as $k => $v) {
    echo "  $k: $v\n";
}

// Check ims_uni_account_users
$result = $mysqli->query("SELECT * FROM ims_uni_account_users WHERE uid = 1");
echo "\nims_uni_account_users (uid=1):\n";
if ($row = $result->fetch_assoc()) {
    foreach ($row as $k => $v) {
        echo "  $k: $v\n";
    }
}
