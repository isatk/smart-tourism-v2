<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// Check failed login records
$result = $mysqli->query("SELECT * FROM users_failed_login WHERE username = 'admin'");
if ($row = $result->fetch_assoc()) {
    echo "Failed login records:\n";
    print_r($row);
} else {
    echo "No failed login records for 'admin'\n";
}

// Check user status
$result = $mysqli->query("SELECT uid, username, status, type FROM users WHERE username = 'admin'");
if ($row = $result->fetch_assoc()) {
    echo "\nUser status:\n";
    print_r($row);
}
