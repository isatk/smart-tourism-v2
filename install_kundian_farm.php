<?php
// 为kundian_farm模块创建表
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

$manifest_file = '/www/wwwroot/tourist/addons/kundian_farm/manifest.xml';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "开始为 kundian_farm 模块创建表...\n\n";
    
    $xml = file_get_contents($manifest_file);
    
    if (preg_match('/<install><!\[CDATA\[(.*?)\]\]><\/install>/s', $xml, $matches)) {
        $sql_content = $matches[1];
        
        $statements = explode(';', $sql_content);
        $count = 0;
        
        foreach ($statements as $stmt) {
            $stmt = trim($stmt);
            if (empty($stmt) || strpos($stmt, '--') === 0) continue;
            
            try {
                $pdo->exec($stmt);
                $count++;
            } catch (Exception $e) {
                // 忽略错误
            }
        }
        
        echo "执行了 $count 条SQL语句\n";
    }
    
    // 验证
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_cqkundian_farm_%'");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    echo "\nkundian_farm 模块现在有 " . count($tables) . " 个表\n";
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
