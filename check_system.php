<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// Check uni_account
$result = $mysqli->query("SELECT uniacid, name, groupid FROM ims_uni_account LIMIT 5");
echo "Uni Accounts:\n";
while ($row = $result->fetch_assoc()) {
    echo "- ID: {$row['uniacid']}, Name: {$row['name']}, Group: {$row['groupid']}\n";
}

// Check if there are modules installed
$result = $mysqli->query("SELECT name, version FROM ims_modules LIMIT 10");
echo "\nInstalled Modules:\n";
while ($row = $result->fetch_assoc()) {
    echo "- {$row['name']} v{$row['version']}\n";
}
