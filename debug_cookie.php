<?php
echo "=== Cookie调试 ===\n";
echo "Raw COOKIE:\n";
print_r($_COOKIE);

echo "\n\nconfig cookie pre: " . (defined('IA_ROOT') ? '' : 'not defined') . "\n";

// Load config
require '/www/wwwroot/tourist/data/config.php';
echo "cookie pre: " . $config['cookie']['pre'] . "\n";
echo "cookie domain: '" . $config['cookie']['domain'] . "'\n";
echo "cookie path: " . $config['cookie']['path'] . "\n\n";

$cplen = strlen($config['cookie']['pre']);
echo "Prefix length: $cplen\n\n";

$_GPC = [];
foreach($_COOKIE as $key => $value) {
    echo "Processing cookie: '$key'\n";
    if(substr($key, 0, $cplen) == $config['cookie']['pre']) {
        $stripped = substr($key, $cplen);
        $_GPC[$stripped] = $value;
        echo "  -> Stripped to: '$stripped'\n";
    } else {
        echo "  -> Does not match prefix, skipped\n";
    }
}

echo "\n\nGPC after processing:\n";
print_r($_GPC);
