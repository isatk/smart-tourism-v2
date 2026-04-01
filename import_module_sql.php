<?php
// 导入模块SQL文件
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
    
    echo "开始导入模块SQL...\n\n";
    
    foreach ($modules as $sql_file) {
        if (!file_exists($sql_file)) {
            echo "文件不存在: $sql_file\n";
            continue;
        }
        
        $module_name = basename(dirname($sql_file));
        echo "=== 导入模块: $module_name ===\n";
        
        $sql = file_get_contents($sql_file);
        
        // 替换表前缀
        $sql = str_replace('ims_', 'ims_', $sql);
        
        // 分割SQL语句
        $statements = explode(';', $sql);
        
        $count = 0;
        foreach ($statements as $stmt) {
            $stmt = trim($stmt);
            if (empty($stmt) || strpos($stmt, '--') === 0) continue;
            if (preg_match('/^(CREATE TABLE|DROP TABLE|INSERT INTO)/i', $stmt)) {
                try {
                    $pdo->exec($stmt);
                    $count++;
                } catch (Exception $e) {
                    // 忽略错误，继续执行
                }
            }
        }
        
        echo "执行了 $count 条SQL语句\n\n";
    }
    
    echo "完成！\n";
    
    // 验证表是否创建成功
    echo "\n=== 验证导入结果 ===\n";
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_fyly_sun%'");
    $fyly_tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    echo "飞悦旅游模块表数量: " . count($fyly_tables) . "\n";
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
