<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');

// Check uni_account table
$result = $mysqli->query("SELECT uniacid, name, type FROM ims_uni_account LIMIT 5");
echo "Uni Accounts:\n";
while ($row = $result->fetch_assoc()) {
    print_r($row);
}

// Check site_multi
$result = $mysqli->query("SHOW TABLES LIKE '%site_multi%'");
echo "\nSite Multi tables:\n";
while ($row = $result->fetch_row()) {
    echo "- $row[0]\n";
}
