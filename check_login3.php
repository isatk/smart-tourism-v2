<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// Check failed login records - correct table name
$result = $mysqli->query("SELECT * FROM ims_ims_users_failed_login WHERE username = 'admin'");
if ($row = $result->fetch_assoc()) {
    echo "Failed login records:\n";
    print_r($row);
} else {
    echo "No failed login records for 'admin'\n";
}
