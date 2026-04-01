SELECT table_name, COUNT(*) as count 
FROM information_schema.tables 
WHERE table_schema='weiqing' 
GROUP BY SUBSTRING_INDEX(table_name, '_', 3);
