<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// List all tables
$result = $mysqli->query("SHOW TABLES");
$all_tables = [];
while ($row = $result->fetch_row()) {
    $all_tables[] = $row[0];
}

// Find account-related tables
echo "Account related tables:\n";
foreach ($all_tables as $t) {
    if (strpos($t, 'account') !== false || strpos($t, 'user') !== false) {
        echo "- $t\n";
    }
}

// Check if there are users in the account system
$result = $mysqli->query("SELECT * FROM ims_uni_account_users LIMIT 3");
if ($result) {
    echo "\nims_uni_account_users sample:\n";
    while ($row = $result->fetch_assoc()) {
        echo "- UID: {$row['uid']}, Username: {$row['username']}\n";
    }
}
