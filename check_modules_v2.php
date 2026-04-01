<?php
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    
    // 获取所有表
    $stmt = $pdo->query("SHOW TABLES");
    $all_tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    
    // 模块标识
    $modules = [
        'hawk_scenic' => '景区旅游',
        'fyly_sun' => '飞悦旅游',
        'kundian_farm' => '智慧农场',
        'we7_wmall' => '啦啦外卖',
        'ewei_shopv2' => '人人商城'
    ];
    
    echo "=== 各模块数据表检查 ===\n\n";
    
    foreach ($modules as $mod => $name) {
        echo "【$name ($mod)】\n";
        
        // 查找包含模块标识的表
        $mod_tables = [];
        foreach ($all_tables as $t) {
            // 跳过 ims_ims_ 前缀的表
            if (strpos($t, 'ims_ims_') === 0) continue;
            if (stripos($t, $mod) !== false) {
                $mod_tables[] = $t;
            }
        }
        
        if (count($mod_tables) > 0) {
            echo "共 " . count($mod_tables) . " 个表:\n";
            $total = 0;
            foreach ($mod_tables as $t) {
                $cnt = $pdo->query("SELECT COUNT(*) FROM `$t`")->fetchColumn();
                $total += $cnt;
                if ($cnt > 0) echo "  $cnt - " . substr($t, 4) . "\n";
            }
            echo "总记录: $total\n\n";
        } else {
            echo "无对应表（模块可能未初始化数据库）\n\n";
        }
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
