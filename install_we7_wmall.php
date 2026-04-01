<?php
error_reporting(E_ALL);
$host = '127.0.0.1';
$dbname = 'weiqing';
$user = 'root';
$pass = 'Tourist2024!';

$install_file = '/www/wwwroot/tourist/addons/we7_wmall/install.php';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "读取install.php...\n";
    $content = file_get_contents($install_file);
    
    // 提取 $installSql 变量
    if (preg_match('/\$installSql\s*=\s*<<<sql\s*(.*?)sql;/s', $content, $matches)) {
        $sql_content = $matches[1];
        echo "找到SQL内容, 长度: " . strlen($sql_content) . "\n";
        
        // 分割并执行
        $statements = explode(';', $sql_content);
        $count = 0;
        $error_count = 0;
        
        foreach ($statements as $i => $stmt) {
            $stmt = trim($stmt);
            if (empty($stmt) || strpos($stmt, '--') === 0) continue;
            if (strpos($stmt, 'DROP TABLE') === 0 || strpos($stmt, 'CREATE TABLE') === 0) {
                try {
                    $pdo->exec($stmt);
                    $count++;
                } catch (Exception $e) {
                    $error_count++;
                }
            }
        }
        
        echo "成功执行: $count 条\n";
        echo "错误: $error_count 条\n";
    } else {
        echo "未找到SQL内容\n";
    }
    
    // 验证
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_tiny_wmall_%'");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    echo "\nwe7_wmall 模块现在有 " . count($tables) . " 个表\n";
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
