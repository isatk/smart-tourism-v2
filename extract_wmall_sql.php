<?php
// 提取SQL并保存到文件
$install_file = '/www/wwwroot/tourist/addons/we7_wmall/install.php';
$output_file = '/tmp/wmall_install.sql';

$content = file_get_contents($install_file);

if (preg_match('/\$installSql\s*=\s*<<<sql\s*(.*?)sql;/s', $content, $matches)) {
    $sql_content = $matches[1];
    file_put_contents($output_file, $sql_content);
    echo "SQL已保存到 $output_file\n";
    echo "大小: " . strlen($sql_content) . " bytes\n";
} else {
    echo "未找到SQL\n";
}
