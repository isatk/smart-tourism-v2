<?php
// 分批导入SQL文件
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

$modules = [
    '/www/wwwroot/tourist/addons/fyly_sun/db.sql',
    '/www/wwwroot/tourist/addons/hawk_scenic/db.sql',
    '/www/wwwroot/tourist/addons/kundian_farm/db.sql',
    '/www/wwwroot/tourist/addons/we7_wmall/db.sql',
    '/www/wwwroot/tourist/addons/ewei_shopv2/db.sql',
];

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "开始导入...\n";
    
    $total_tables = 0;
    
    foreach ($modules as $sql_file) {
        if (!file_exists($sql_file)) {
            echo "不存在: $sql_file\n";
            continue;
        }
        
        $module_name = basename(dirname($sql_file));
        echo "\n=== $module_name ===\n";
        
        $sql = file_get_contents($sql_file);
        
        // 只提取 CREATE TABLE 语句
        preg_match_all('/CREATE TABLE[\\s\\S]*?;/i', $sql, $matches);
        
        $count = 0;
        foreach ($matches[0] as $table_sql) {
            // 替换表前缀
            $table_sql = str_replace('ims_', 'ims_', $table_sql);
            
            try {
                $pdo->exec($table_sql);
                $count++;
            } catch (Exception $e) {
                // 表可能已存在，忽略错误
            }
        }
        
        echo "创建了 $count 个表\n";
        $total_tables += $count;
    }
    
    echo "\n总共创建了 $total_tables 个表\n";
    
    // 验证
    echo "\n=== 验证 ===\n";
    foreach (['fyly_sun', 'hawk_scenic', 'kundian_farm', 'we7_wmall', 'ewei_shopv2'] as $mod) {
        $stmt = $pdo->query("SHOW TABLES LIKE 'ims_{$mod}_%'");
        $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
        echo "$mod: " . count($tables) . " 表\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
