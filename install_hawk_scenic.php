<?php
// 从manifest.xml提取CREATE TABLE语句并执行
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

$manifest_file = '/www/wwwroot/tourist/addons/hawk_scenic/manifest.xml';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "开始为 hawk_scenic 模块创建表...\n\n";
    
    // 读取manifest.xml
    $xml = file_get_contents($manifest_file);
    
    // 提取install标签内容
    if (preg_match('/<install><!\[CDATA\[(.*?)\]\]><\/install>/s', $xml, $matches)) {
        $sql_content = $matches[1];
        
        // 替换表前缀 ims_hscenic_ -> ims_hscenic_
        // (实际上应该保持原样，因为manifest里已经是正确的格式)
        
        // 分割并执行每条SQL
        $statements = explode(';', $sql_content);
        $count = 0;
        
        foreach ($statements as $stmt) {
            $stmt = trim($stmt);
            if (empty($stmt)) continue;
            
            // 跳过注释
            if (strpos($stmt, '--') === 0) continue;
            
            // 确保表前缀正确
            $stmt = str_replace('ims_hscenic_', 'ims_hscenic_', $stmt);
            
            try {
                $pdo->exec($stmt);
                $count++;
            } catch (Exception $e) {
                // 可能表已存在，忽略错误
            }
        }
        
        echo "执行了 $count 条SQL语句\n";
    } else {
        echo "未找到install标签\n";
    }
    
    // 验证
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_hscenic_%'");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    echo "\nhawk_scenic 模块现在有 " . count($tables) . " 个表\n";
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
