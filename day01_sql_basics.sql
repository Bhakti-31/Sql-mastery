/*
  Day 1: SQL Basics (SELECT, WHERE, DISTINCT, ORDER BY, LIMIT, IS NULL)
  Dataset: Olist Brazilian E-Commerce (MySQL 8.0)
  LeetCode SQL 50: 1757, 584, 595, 1148, 1683
*/

-- ==========================================
-- PART A: OLIST E-COMMERCE PRACTICE QUERIES
-- ==========================================

-- Q1: Canceled Orders Audit (Top 10 latest canceled orders)
SELECT
    order_id,
    customer_id,
    order_purchase_timestamp
FROM orders
WHERE order_status = 'canceled'
ORDER BY order_purchase_timestamp DESC
LIMIT 10;

-- Q2: Mid-Ticket Payment Filter (credit_card or boleto, 100 to 500 BRL)
SELECT
    order_id,
    payment_type,
    payment_value AS amount_brl
FROM payments
WHERE payment_type IN ('credit_card', 'boleto')
  AND payment_value BETWEEN 100 AND 500
ORDER BY amount_brl DESC;

-- Q3: Stuck Shipments Check (Missing delivery date + shipped/invoiced)
SELECT
    order_id,
    order_status,
    order_purchase_timestamp
FROM orders
WHERE order_delivered_customer_date IS NULL
  AND order_status IN ('shipped', 'invoiced');

-- Q4: Target Region Seller Discovery (Unique city-state pairs in SP/RJ starting with 'sao')
SELECT DISTINCT
    seller_city,
    seller_state
FROM sellers
WHERE seller_state IN ('SP', 'RJ')
  AND seller_city LIKE 'sao%'
ORDER BY seller_state ASC, seller_city ASC;

-- Q5: March 2018 High-Freight Anomaly (Half-open date range to avoid midnight trap)
SELECT
    order_id,
    product_id,
    price,
    freight_value,
    (price + freight_value) AS total_item_cost
FROM order_items
WHERE shipping_limit_date >= '2018-03-01'
  AND shipping_limit_date <  '2018-04-01'
  AND freight_value > 50
  AND price < 100
ORDER BY total_item_cost DESC
LIMIT 15;

-- ==========================================
-- PART B: LEETCODE SQL 50 (SELECT SECTION)
-- ==========================================

-- 1757. Recyclable and Low Fat Products
SELECT product_id
FROM Products
WHERE low_fats = 'Y'
  AND recyclable = 'Y';

-- 584. Find Customer Referee (Three-Valued Logic: NULL handling)
SELECT name
FROM Customer
WHERE referee_id != 2
   OR referee_id IS NULL;

-- 595. Big Countries
SELECT name, population, area
FROM World
WHERE area >= 3000000
   OR population >= 25000000;

-- 1148. Article Views I
SELECT DISTINCT author_id AS id
FROM Views
WHERE author_id = viewer_id
ORDER BY id ASC;

-- 1683. Invalid Tweets (CHAR_LENGTH counts characters, not bytes)
SELECT tweet_id
FROM Tweets
WHERE CHAR_LENGTH(content) > 15;
