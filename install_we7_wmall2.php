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
    
    if (preg_match('/\$installSql\s*=\s*<<<sql\s*(.*?)sql;/s', $content, $matches)) {
        $sql_content = $matches[1];
        
        // 分割SQL但保持CREATE TABLE语句完整
        $lines = explode("\n", $sql_content);
        $statements = [];
        $current = '';
        
        foreach ($lines as $line) {
            $trimmed = trim($line);
            if (empty($trimmed)) continue;
            
            $current .= $line . "\n";
            
            // 如果是完整的CREATE TABLE或DROP TABLE语句
            if (preg_match('/(DROP TABLE|CREATE TABLE).*;$/', $current, $m)) {
                $statements[] = trim($current);
                $current = '';
            }
        }
        
        echo "找到 " . count($statements) . " 条SQL语句\n";
        
        $count = 0;
        foreach ($statements as $i => $stmt) {
            if (strlen($stmt) < 10) continue;
            
            try {
                $pdo->exec($stmt);
                $count++;
                if ($count % 20 == 0) {
                    echo "已执行: $count / " . count($statements) . "\n";
                }
            } catch (Exception $e) {
                // 忽略错误继续
            }
        }
        
        echo "成功执行: $count 条\n";
    }
    
    // 验证
    $stmt = $pdo->query("SHOW TABLES LIKE 'ims_tiny_wmall_%'");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    echo "\nwe7_wmall 模块现在有 " . count($tables) . " 个表\n";
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
