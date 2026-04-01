<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    echo "=== 各模块表统计（正确前缀）===\n\n";
    
    $modules = [
        'fyly_sun' => ['飞悦旅游', 'ims_fyly_sun_'],
        'hawk_scenic' => ['景区旅游', 'ims_hscenic_'],
        'kundian_farm' => ['智慧农场', 'ims_cqkundian_farm_'],
        'we7_wmall' => ['啦啦外卖', 'ims_wmall_'],
        'ewei_shopv2' => ['人人商城', 'ims_ewei_shop_']
    ];
    
    foreach ($modules as $mod => $info) {
        list($name, $prefix) = $info;
        $stmt = $pdo->query("SHOW TABLES LIKE '$prefix%'");
        $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
        echo "$name ($mod): " . count($tables) . " 个表\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
