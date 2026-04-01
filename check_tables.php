<?php
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$result = $mysqli->query("SHOW TABLES");
$site_tables = [];
while ($row = $result->fetch_row()) {
    if (strpos($row[0], 'site') !== false) {
        $site_tables[] = $row[0];
    }
}
echo "Site related tables:\n";
foreach ($site_tables as $t) echo "- $t\n";
