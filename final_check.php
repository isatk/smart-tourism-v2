<?php
$pdo = new PDO("mysql:host=127.0.0.1;dbname=weiqing;charset=utf8", "root", "Tourist2024!");

echo "=== 各模块表统计（最终）===\n\n";

$modules = [
    'fyly_sun' => ['飞悦旅游', 'ims_fyly_sun_'],
    'hawk_scenic' => ['景区旅游', 'ims_hscenic_'],
    'kundian_farm' => ['智慧农场', 'ims_cqkundian_farm_'],
    'we7_wmall' => ['啦啦外卖', 'ims_tiny_wmall_'],
    'ewei_shopv2' => ['人人商城', 'ims_ewei_shop_']
];

$total = 0;
foreach ($modules as $mod => $info) {
    list($name, $prefix) = $info;
    $stmt = $pdo->query("SHOW TABLES LIKE '$prefix%'");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    $count = count($tables);
    $total += $count;
    echo "$name: $count 个表\n";
}

echo "\n总计: $total 个表\n";
