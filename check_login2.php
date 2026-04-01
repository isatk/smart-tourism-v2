<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// List tables with 'failed' in name
$result = $mysqli->query("SHOW TABLES LIKE '%failed%'");
echo "Tables with 'failed':\n";
while ($row = $result->fetch_row()) {
    echo "- $row[0]\n";
}

// Check user status - use ims_users
$result = $mysqli->query("SELECT uid, username, status, type FROM ims_users WHERE username = 'admin'");
if ($row = $result->fetch_assoc()) {
    echo "\nUser status:\n";
    print_r($row);
}
