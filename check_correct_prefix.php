<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    echo "=== 各模块正确表前缀检查 ===\n\n";
    
    $modules = [
        'fyly_sun' => '飞悦旅游',
        'hawk_scenic' => '景区旅游',
        'kundian_farm' => '智慧农场',
        'we7_wmall' => '啦啦外卖',
        'ewei_shopv2' => '人人商城'
    ];
    
    foreach ($modules as $mod => $name) {
        // 根据manifest确定实际表前缀
        $prefixes = [
            'fyly_sun' => 'ims_fyly_sun_',
            'hawk_scenic' => 'ims_hscenic_',
            'kundian_farm' => 'ims_kundian_farm_',
            'we7_wmall' => 'ims_wmall_',
            'ewei_shopv2' => 'ims_ewei_shop_'
        ];
        
        $prefix = $prefixes[$mod];
        $stmt = $pdo->query("SHOW TABLES LIKE '$prefix%'");
        $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
        $count = count($tables);
        
        echo "$name ($mod): $count 个表\n";
        if ($count > 0 && $count < 5) {
            foreach ($tables as $t) {
                echo "  - " . substr($t, strlen('ims_')) . "\n";
            }
        }
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
