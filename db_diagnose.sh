#!/bin/bash
echo "=== MySQL版本 ==="
mysql -uroot -pTourist2024! -e "SELECT VERSION();" 2>/dev/null

echo ""
echo "=== 内存相关参数 ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'innodb_buffer_pool_size';" 2>/dev/null
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'innodb_log_file_size';" 2>/dev/null
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'max_connections';" 2>/dev/null
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'tmp_table_size';" 2>/dev/null

echo ""
echo "=== 慢查询状态 ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'slow_query_log';" 2>/dev/null
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'long_query_time';" 2>/dev/null

echo ""
echo "=== 数据库大小 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_SCHEMA AS 'Database', ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size_MB' FROM information_schema.tables WHERE TABLE_SCHEMA = 'weiqing' GROUP BY TABLE_SCHEMA;" 2>/dev/null

echo ""
echo "=== 表数量 ==="
mysql -uroot -pTourist2024! -e "SELECT COUNT(*) AS table_count FROM information_schema.tables WHERE TABLE_SCHEMA = 'weiqing';" 2>/dev/null

echo ""
echo "=== 大表列表 (前20) ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS, ROUND(data_length / 1024 / 1024, 2) AS data_mb, ROUND(index_length / 1024 / 1024, 2) AS index_mb FROM information_schema.tables WHERE TABLE_SCHEMA = 'weiqing' AND TABLE_ROWS > 10000 ORDER BY data_length DESC LIMIT 20;" 2>/dev/null

echo ""
echo "=== 目标订单表大小 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS, ROUND(data_length / 1024 / 1024, 2) AS data_mb, ROUND(index_length / 1024 / 1024, 2) AS index_mb FROM information_schema.tables WHERE TABLE_SCHEMA = 'weiqing' AND TABLE_NAME IN ('ims_ewei_shopv2_order', 'ims_fyly_sun_order', 'ims_we7_wmall_order');" 2>/dev/null

echo ""
echo "=== 日志表列表 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS FROM information_schema.tables WHERE TABLE_SCHEMA = 'weiqing' AND (TABLE_NAME LIKE '%log%' OR TABLE_NAME LIKE '%Log%') LIMIT 20;" 2>/dev/null

echo ""
echo "=== 操作记录表列表 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS FROM information_schema.tables WHERE TABLE_SCHEMA = 'weiqing' AND (TABLE_NAME LIKE '%record%' OR TABLE_NAME LIKE '%history%' OR TABLE_NAME LIKE '%operate%') LIMIT 20;" 2>/dev/null

echo ""
echo "=== 现有分区情况 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, PARTITION_NAME, TABLE_ROWS FROM information_schema.partitions WHERE TABLE_SCHEMA = 'weiqing' AND PARTITION_NAME IS NOT NULL LIMIT 50;" 2>/dev/null
