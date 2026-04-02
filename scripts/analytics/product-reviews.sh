#!/bin/bash
# =====================================================
# 产品评论分析
# 分析用户评价和满意度
# =====================================================

DB_HOST="192.168.1.5"
DB_PORT="3306"
DB_USER="root"
DB_PASS="root123"
DB_NAME="weiqing"

OUTPUT_DIR="/data/analytics/output"
mkdir -p "$OUTPUT_DIR"

echo "=============================================="
echo "产品评论分析"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=============================================="

# 整体评分统计
echo ""
echo "【整体评分统计】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    COUNT(*) AS 总评价数,
    ROUND(AVG(rating), 2) AS 平均评分,
    SUM(CASE WHEN rating = 5 THEN 1 ELSE 0 END) AS 五星评价,
    SUM(CASE WHEN rating = 4 THEN 1 ELSE 0 END) AS 四星评价,
    SUM(CASE WHEN rating = 3 THEN 1 ELSE 0 END) AS 三星评价,
    SUM(CASE WHEN rating = 2 THEN 1 ELSE 0 END) AS 二星评价,
    SUM(CASE WHEN rating = 1 THEN 1 ELSE 0 END) AS 一星评价,
    CONCAT(ROUND(SUM(CASE WHEN rating >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2), '%') AS 好评率
FROM reviews WHERE status = 1;
" 2>/dev/null

# 各产品类型评分
echo ""
echo "【各产品类型评分】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type AS 产品类型,
    COUNT(*) AS 评价数,
    ROUND(AVG(rating), 2) AS 平均评分,
    CONCAT(ROUND(SUM(CASE WHEN rating >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2), '%') AS 好评率,
    SUM(CASE WHEN reply IS NOT NULL AND reply != '' THEN 1 ELSE 0 END) AS 已回复数,
    ROUND(SUM(CASE WHEN reply IS NOT NULL AND reply != '' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS 回复率
FROM reviews
WHERE status = 1
GROUP BY type;
" 2>/dev/null

# 景点评分排行
echo ""
echo "【景点评分排行 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    r.item_id AS 景点ID,
    a.name AS 景点名称,
    COUNT(*) AS 评价数,
    ROUND(AVG(r.rating), 2) AS 平均评分,
    CONCAT(ROUND(SUM(CASE WHEN r.rating >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2), '%') AS 好评率
FROM reviews r
JOIN attractions a ON r.item_id = a.id
WHERE r.type = 'attraction' AND r.status = 1
GROUP BY r.item_id, a.name
HAVING 评价数 >= 3
ORDER BY 平均评分 DESC, 评价数 DESC
LIMIT 10;
" 2>/dev/null

# 酒店评分排行
echo ""
echo "【酒店评分排行 TOP10】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    r.item_id AS 酒店ID,
    h.name AS 酒店名称,
    COUNT(*) AS 评价数,
    ROUND(AVG(r.rating), 2) AS 平均评分,
    CONCAT(ROUND(SUM(CASE WHEN r.rating >= 4 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2), '%') AS 好评率
FROM reviews r
JOIN hotels h ON r.item_id = h.id
WHERE r.type = 'hotel' AND r.status = 1
GROUP BY r.item_id, h.name
HAVING 评价数 >= 3
ORDER BY 平均评分 DESC, 评价数 DESC
LIMIT 10;
" 2>/dev/null

# 低分评价产品
echo ""
echo "【需改进产品(评分<3)】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    r.item_id AS 产品ID,
    r.item_name AS 产品名称,
    type AS 产品类型,
    COUNT(*) AS 评价数,
    ROUND(AVG(r.rating), 2) AS 平均评分
FROM reviews r
WHERE r.status = 1
GROUP BY item_id, item_name, type
HAVING 平均评分 < 3 AND 评价数 >= 3
ORDER BY 平均评分 ASC;
" 2>/dev/null

# 差评关键词
echo ""
echo "【差评内容示例】"
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    item_name AS 产品名称,
    rating AS 评分,
    content AS 评价内容,
    create_time AS 评价时间
FROM reviews
WHERE status = 1 AND rating <= 2
ORDER BY create_time DESC
LIMIT 10;
" 2>/dev/null

# 输出CSV
mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
SELECT 
    type,
    item_id,
    item_name,
    COUNT(*) as review_count,
    ROUND(AVG(rating), 2) as avg_rating,
    SUM(CASE WHEN rating >= 4 THEN 1 ELSE 0 END) as good_reviews,
    SUM(CASE WHEN rating = 5 THEN 1 ELSE 0 END) as five_star,
    SUM(CASE WHEN rating <= 2 THEN 1 ELSE 0 END) as bad_reviews,
    SUM(CASE WHEN reply IS NOT NULL AND reply != '' THEN 1 ELSE 0 END) as replied_count
FROM reviews
WHERE status = 1
GROUP BY type, item_id, item_name;
" 2>/dev/null > "$OUTPUT_DIR/product-reviews.csv"

echo ""
echo "报告已导出至: $OUTPUT_DIR/product-reviews.csv"
echo "=============================================="
