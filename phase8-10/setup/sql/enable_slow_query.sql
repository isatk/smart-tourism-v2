SET GLOBAL slow_query_log = 'ON';
SET GLOBAL slow_query_log_file = '/data/log/mysql/slow_query.log';
SET GLOBAL long_query_time = 2;
SET GLOBAL log_queries_not_using_indexes = 'ON';
SELECT @@slow_query_log, @@slow_query_log_file, @@long_query_time;
