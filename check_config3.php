<?php
define('IN_IA', true);

echo "Including config...\n";
$result = include '/www/wwwroot/tourist/data/config.php';
echo "After include\n";

echo "Result type: " . gettype($result) . "\n";
echo "Result value: ";
var_dump($result);

// Let's also check if the file is being read correctly
echo "\nFile contents check:\n";
$content = file_get_contents('/www/wwwroot/tourist/data/config.php');
echo "First 100 chars: " . substr($content, 0, 100) . "\n";
