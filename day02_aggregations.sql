/*
  Day 2: Aggregations & Grouping (COUNT, SUM, AVG, MIN/MAX, GROUP BY, HAVING,
         COUNT DISTINCT, Conditional Aggregation, Percent of Total, WITH ROLLUP)
  Dataset: Olist Brazilian E-Commerce (MySQL 8.0)
  LeetCode SQL 50: 2356, 596, 1729, 1141, 620
*/

-- ==========================================
-- PART A: OLIST E-COMMERCE PRACTICE QUERIES (5)
-- ==========================================

-- Q1: Order Status Health Check (COUNT(*) vs COUNT(col) NULL behavior)
SELECT
    order_status,
    COUNT(*) AS total_orders,
    COUNT(order_delivered_customer_date) AS delivered_date_count
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Q2: Top Customer Hubs (Multi-column GROUP BY, COUNT DISTINCT, HAVING)
SELECT
    customer_state,
    customer_city,
    COUNT(customer_id) AS total_order_instances,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers
GROUP BY customer_state, customer_city
HAVING COUNT(DISTINCT customer_unique_id) > 500
ORDER BY unique_customers DESC;

-- Q3: 2018 High-Volume Seller Audit (Half-open date range + GROUP BY + HAVING)
SELECT
    seller_id,
    COUNT(*) AS total_items_sold,
    SUM(price) AS total_sales_revenue,
    AVG(freight_value) AS avg_freight,
    MAX(price) AS max_item_price
FROM order_items
WHERE shipping_limit_date >= '2018-01-01'
  AND shipping_limit_date <  '2019-01-01'
GROUP BY seller_id
HAVING COUNT(*) >= 50
   AND SUM(price) > 10000
ORDER BY total_sales_revenue DESC
LIMIT 10;

-- Q4: Payment Mix & High-Installment Share (Conditional Aggregation + % of Total)
SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    SUM(payment_value) AS total_revenue,
    SUM(CASE WHEN payment_installments >= 6 THEN 1 ELSE 0 END) AS high_installment_txns,
    ROUND(
        100.0 * SUM(payment_value) / (SELECT SUM(payment_value) FROM payments),
        2
    ) AS revenue_share_pct
FROM payments
GROUP BY payment_type
ORDER BY total_revenue DESC;

-- Q5: Heavy Products Rollup Summary (WHERE + GROUP BY ... WITH ROLLUP)
SELECT
    product_category_name,
    COUNT(*) AS product_count,
    ROUND(AVG(product_weight_g), 2) AS avg_weight_g,
    MIN(product_photos_qty) AS min_photos_qty
FROM products
WHERE product_weight_g > 1000
  AND product_category_name IS NOT NULL
GROUP BY product_category_name WITH ROLLUP;

-- ==========================================
-- PART B: LEETCODE SQL 50 (5)
-- ==========================================

-- Q6: 2356. Number of Unique Subjects Taught by Each Teacher
SELECT
    teacher_id,
    COUNT(DISTINCT subject_id) AS cnt
FROM Teacher
GROUP BY teacher_id;

-- Q7: 596. Classes More Than 5 Students
SELECT class
FROM Courses
GROUP BY class
HAVING COUNT(*) >= 5;

-- Q8: 1729. Find Followers Count
SELECT
    user_id,
    COUNT(follower_id) AS followers_count
FROM Followers
GROUP BY user_id
ORDER BY user_id ASC;

-- Q9: 1141. User Activity for the Past 30 Days I
SELECT
    activity_date AS day,
    COUNT(DISTINCT user_id) AS active_users
FROM Activity
WHERE activity_date BETWEEN '2019-06-28' AND '2019-07-27'
GROUP BY activity_date;

-- Q10: 620. Not Boring Movies (Modulo for odd IDs + single quotes)
SELECT
    id,
    movie,
    description,
    rating
FROM Cinema
WHERE id % 2 = 1
  AND description != 'boring'
ORDER BY rating DESC;
