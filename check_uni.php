<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// Check uni_account table
$result = $mysqli->query("DESCRIBE ims_uni_account");
echo "ims_uni_account columns:\n";
while ($row = $result->fetch_assoc()) {
    echo "- " . $row['Field'] . "\n";
}
