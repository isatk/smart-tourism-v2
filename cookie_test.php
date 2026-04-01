<?php
// 简单的测试页面，显示收到的Cookie
header('Content-Type: text/html; charset=utf-8');
echo "<h2>Cookie测试</h2>";
echo "<p>收到的Cookie:</p>";
echo "<pre>";
print_r($_COOKIE);
echo "</pre>";

echo "<p>尝试设置测试Cookie:</p>";
setcookie('test_cookie', 'hello_world', time() + 3600, '/');
echo "<script>document.write('Test cookie should be set');</script>";
