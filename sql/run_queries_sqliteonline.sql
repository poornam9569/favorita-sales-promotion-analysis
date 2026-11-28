-- Favorita SQL queries (run ONE query at a time in sqliteonline, after running setup_tables_sqliteonline.sql)
-- Tables: stores, sales_monthly, transactions_monthly, oil_monthly, holidays_monthly
-- sales_monthly = average daily sales and promotion per store x family x month (6 families, Jan 2016 - Jul 2017)

-- Q1. How many rows does each table hold?
SELECT 'stores' AS tbl, COUNT(*) AS n_rows FROM stores
UNION ALL SELECT 'sales_monthly', COUNT(*) FROM sales_monthly
UNION ALL SELECT 'transactions_monthly', COUNT(*) FROM transactions_monthly
UNION ALL SELECT 'oil_monthly', COUNT(*) FROM oil_monthly
UNION ALL SELECT 'holidays_monthly', COUNT(*) FROM holidays_monthly;

-- Q2. How do average daily sales per store-family change month by month?
SELECT month, ROUND(AVG(avg_daily_sales), 1) AS avg_daily_sales, ROUND(AVG(avg_promo), 1) AS avg_promo_items
FROM sales_monthly
GROUP BY month
ORDER BY month;

-- Q3. Which family sells the most on an average day, and which sells the least?
SELECT family, COUNT(*) AS n_rows, ROUND(AVG(avg_daily_sales), 1) AS avg_daily_sales,
       ROUND(MIN(avg_daily_sales), 1) AS min_sales, ROUND(MAX(avg_daily_sales), 1) AS max_sales
FROM sales_monthly
GROUP BY family
ORDER BY avg_daily_sales DESC;

-- Q4. How do store types compare on sales? (JOIN with stores)
SELECT st.type, COUNT(DISTINCT st.store_nbr) AS n_stores, ROUND(AVG(s.avg_daily_sales), 1) AS avg_daily_sales
FROM sales_monthly s
JOIN stores st ON st.store_nbr = s.store_nbr
GROUP BY st.type
ORDER BY avg_daily_sales DESC;

-- Q5. Which cities (with at least 2 stores) have the highest average daily sales? (JOIN + HAVING)
SELECT st.city, COUNT(DISTINCT st.store_nbr) AS n_stores, ROUND(AVG(s.avg_daily_sales), 1) AS avg_daily_sales
FROM sales_monthly s
JOIN stores st ON st.store_nbr = s.store_nbr
GROUP BY st.city
HAVING n_stores >= 2
ORDER BY avg_daily_sales DESC
LIMIT 10;

-- Q6. Within each family, do high-promotion months sell more than low-promotion months? (CASE WHEN)
SELECT family,
       ROUND(AVG(CASE WHEN avg_promo < 10 THEN avg_daily_sales END), 1) AS sales_low_promo,
       ROUND(AVG(CASE WHEN avg_promo >= 10 THEN avg_daily_sales END), 1) AS sales_high_promo,
       COUNT(CASE WHEN avg_promo >= 10 THEN 1 END) AS n_high_promo_rows
FROM sales_monthly
GROUP BY family
ORDER BY family;

-- Q7. What is the month-over-month growth in average daily sales? (window function LAG)
WITH m AS (
    SELECT month, AVG(avg_daily_sales) AS avg_sales FROM sales_monthly GROUP BY month
)
SELECT month, ROUND(avg_sales, 1) AS avg_daily_sales,
       ROUND(100.0 * (avg_sales - LAG(avg_sales) OVER (ORDER BY month)) / LAG(avg_sales) OVER (ORDER BY month), 1) AS pct_growth
FROM m
ORDER BY month;

-- Q8. Do months with more national holidays have different sales? (JOIN with holidays_monthly)
SELECT CASE WHEN h.holiday_days = 0 THEN '0 holidays'
            WHEN h.holiday_days <= 2 THEN '1-2 holidays'
            ELSE '3+ holidays' END AS holiday_group,
       COUNT(DISTINCT s.month) AS n_months, ROUND(AVG(s.avg_daily_sales), 1) AS avg_daily_sales
FROM sales_monthly s
JOIN holidays_monthly h ON h.month = s.month
GROUP BY holiday_group
ORDER BY holiday_group;

-- Q9. Which 10 stores have the highest sales per transaction? (3-table JOIN + subquery)
SELECT t.store_nbr, st.city, st.type,
       ROUND(AVG(m.store_sales / t.avg_transactions), 2) AS sales_per_transaction,
       ROUND(AVG(t.avg_transactions)) AS avg_daily_transactions
FROM (SELECT store_nbr, month, SUM(avg_daily_sales) AS store_sales FROM sales_monthly GROUP BY store_nbr, month) m
JOIN transactions_monthly t ON t.store_nbr = m.store_nbr AND t.month = m.month
JOIN stores st ON st.store_nbr = t.store_nbr
GROUP BY t.store_nbr
ORDER BY sales_per_transaction DESC
LIMIT 10;

-- Q10. Which 5 stores use the most promotion, and how do their sales compare? (HAVING + ORDER BY)
SELECT s.store_nbr, st.city, st.type, ROUND(AVG(s.avg_promo), 1) AS avg_promo_items,
       ROUND(AVG(s.avg_daily_sales), 1) AS avg_daily_sales
FROM sales_monthly s
JOIN stores st ON st.store_nbr = s.store_nbr
GROUP BY s.store_nbr
HAVING COUNT(*) >= 50
ORDER BY avg_promo_items DESC
LIMIT 5;

-- Q11. Does the oil price level relate to sales? (JOIN with oil_monthly, price bands)
SELECT CASE WHEN o.oil_price < 35 THEN '1. Below 35'
            WHEN o.oil_price < 45 THEN '2. 35-45'
            ELSE '3. 45 and above' END AS oil_band,
       COUNT(DISTINCT s.month) AS n_months, ROUND(AVG(s.avg_daily_sales), 1) AS avg_daily_sales
FROM sales_monthly s
JOIN oil_monthly o ON o.month = s.month
GROUP BY oil_band
ORDER BY oil_band;

-- Q12. Rank the families inside each store type (window function RANK)
SELECT * FROM (
    SELECT st.type, s.family, ROUND(AVG(s.avg_daily_sales), 1) AS avg_daily_sales,
           RANK() OVER (PARTITION BY st.type ORDER BY AVG(s.avg_daily_sales) DESC) AS rank_in_type
    FROM sales_monthly s
    JOIN stores st ON st.store_nbr = s.store_nbr
    GROUP BY st.type, s.family
)
WHERE rank_in_type <= 3
ORDER BY type, rank_in_type;

-- Q13. Does higher promotion intensity go with higher sales? (promotion bands)
SELECT CASE WHEN avg_promo < 5 THEN '1. Under 5 items/day'
            WHEN avg_promo < 20 THEN '2. 5-20 items/day'
            WHEN avg_promo < 50 THEN '3. 20-50 items/day'
            ELSE '4. 50+ items/day' END AS promo_band,
       COUNT(*) AS n_rows, ROUND(AVG(avg_daily_sales), 1) AS avg_daily_sales
FROM sales_monthly
GROUP BY promo_band
ORDER BY promo_band;

-- Q14. Jan-Jul 2017 vs Jan-Jul 2016: how did each family grow? (substr + conditional aggregation)
SELECT family,
       ROUND(AVG(CASE WHEN substr(month,1,4) = '2016' AND substr(month,6,2) <= '07' THEN avg_daily_sales END), 1) AS sales_2016,
       ROUND(AVG(CASE WHEN substr(month,1,4) = '2017' THEN avg_daily_sales END), 1) AS sales_2017,
       ROUND(100.0 * (AVG(CASE WHEN substr(month,1,4) = '2017' THEN avg_daily_sales END) /
             AVG(CASE WHEN substr(month,1,4) = '2016' AND substr(month,6,2) <= '07' THEN avg_daily_sales END) - 1), 1) AS pct_growth
FROM sales_monthly
GROUP BY family
ORDER BY pct_growth DESC;
