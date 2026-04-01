#!/bin/bash
# 诊断脚本 - 查询当前数据库状态

echo "=== MySQL版本 ==="
mysql -uroot -pTourist2024! -e "SELECT VERSION();"

echo ""
echo "=== innodb_buffer_pool_size ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'innodb_buffer_pool_size';"

echo ""
echo "=== innodb_log_file_size ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'innodb_log_file_size';"

echo ""
echo "=== max_connections ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'max_connections';"

echo ""
echo "=== slow_query_log ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'slow_query_log';"

echo ""
echo "=== long_query_time ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'long_query_time';"

echo ""
echo "=== tmp_table_size ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'tmp_table_size';"

echo ""
echo "=== 数据库总大小 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_SCHEMA AS db, ROUND(SUM(data_length + index_length)/1024/1024, 2) AS size_mb FROM information_schema.tables WHERE TABLE_SCHEMA='weiqing' GROUP BY TABLE_SCHEMA;"

echo ""
echo "=== 表总数 ==="
mysql -uroot -pTourist2024! -e "SELECT COUNT(*) AS total_tables FROM information_schema.tables WHERE TABLE_SCHEMA='weiqing';"

echo ""
echo "=== 大表列表 (TOP 30 by data_length) ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS, ROUND(data_length/1024/1024,2) AS data_mb, ROUND(index_length/1024/1024,2) AS index_mb, ROUND((data_length+index_length)/1024/1024,2) AS total_mb FROM information_schema.tables WHERE TABLE_SCHEMA='weiqing' AND TABLE_ROWS > 0 ORDER BY data_length DESC LIMIT 30;"

echo ""
echo "=== 目标订单表详情 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS, ROUND(data_length/1024/1024,2) AS data_mb, ROUND(index_length/1024/1024,2) AS index_mb, CREATE_TIME, UPDATE_TIME FROM information_schema.tables WHERE TABLE_SCHEMA='weiqing' AND TABLE_NAME IN ('ims_ewei_shopv2_order','ims_fyly_sun_order','ims_we7_wmall_order');"

echo ""
echo "=== 日志表列表 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS, ROUND(data_length/1024/1024,2) AS data_mb FROM information_schema.tables WHERE TABLE_SCHEMA='weiqing' AND (TABLE_NAME LIKE '%log%' OR TABLE_NAME LIKE '%Log%') AND TABLE_ROWS > 0;"

echo ""
echo "=== 操作记录表列表 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, TABLE_ROWS, ROUND(data_length/1024/1024,2) AS data_mb FROM information_schema.tables WHERE TABLE_SCHEMA='weiqing' AND (TABLE_NAME LIKE '%record%' OR TABLE_NAME LIKE '%history%' OR TABLE_NAME LIKE '%operate%') AND TABLE_ROWS > 0;"

echo ""
echo "=== 现有分区 ==="
mysql -uroot -pTourist2024! -e "SELECT TABLE_NAME, PARTITION_NAME, PARTITION_ORDINAL_POSITION, PARTITION_DESCRIPTION, TABLE_ROWS FROM information_schema.partitions WHERE TABLE_SCHEMA='weiqing' AND PARTITION_NAME IS NOT NULL;"

echo ""
echo "=== 慢查询日志位置 ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'slow_query_log_file';"

echo ""
echo "=== 查询缓存相关 ==="
mysql -uroot -pTourist2024! -e "SHOW VARIABLES LIKE 'query_cache%';"

echo ""
echo "=== 内存信息 ==="
free -h
