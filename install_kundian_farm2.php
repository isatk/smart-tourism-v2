<?php
error_reporting(E_ALL);
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

$manifest_file = '/www/wwwroot/tourist/addons/kundian_farm/manifest.xml';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "读取manifest文件...\n";
    $xml = file_get_contents($manifest_file);
    echo "文件大小: " . strlen($xml) . " bytes\n";
    
    if (preg_match('/<install><!\[CDATA\[(.*?)\]\]><\/install>/s', $xml, $matches)) {
        echo "找到install标签, 内容长度: " . strlen($matches[1]) . "\n";
        
        $sql_content = $matches[1];
        $statements = explode(';', $sql_content);
        echo "SQL语句数量: " . count($statements) . "\n";
        
        $count = 0;
        foreach ($statements as $i => $stmt) {
            $stmt = trim($stmt);
            if (empty($stmt) || strpos($stmt, '--') === 0) continue;
            
            try {
                $pdo->exec($stmt);
                $count++;
            } catch (Exception $e) {
                echo "SQL错误 (第{$i}条): " . substr($stmt, 0, 50) . "...\n";
            }
        }
        
        echo "成功执行: $count 条\n";
    }
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
