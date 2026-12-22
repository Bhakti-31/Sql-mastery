-- ============================================================================
-- Day 04: Joins & Set Operations
-- Dialect: MySQL 8.0
-- Topics: INNER JOIN, LEFT JOIN, Anti-Join, Chained Joins, SELF JOIN,
--         ON vs. WHERE Filter Placement, COUNT(col) Zero-Count Trap, UNION
-- Datasets: Olist E-Commerce (olist_analytics), FoodDash Sandbox (4 tables),
--           LeetCode SQL 50 (1378, 1068, 1581)
-- ============================================================================


-- ============================================================================
-- PART A: OLIST E-COMMERCE PRACTICE QUERIES (4)
-- ============================================================================

-- Q1: Top 5 Delivered Product Categories (3-Table INNER JOIN + GROUP BY)
-- Takeaway: Always exclude NULL categories when business asks for named categories.
SELECT
    p.product_category_name,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM orders o
INNER JOIN order_items oi
  ON o.order_id = oi.order_id
INNER JOIN products p
  ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
  AND p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 5;

-- Q2: March 2018 Delivered Orders & 5-Star Review Audit (LEFT JOIN ON vs. WHERE)
-- Takeaway: Filter right table in ON to preserve unmatched left rows; use half-open
--           date ranges (>= start AND < next_month) for DATETIME columns.
SELECT
    o.order_id,
    o.order_purchase_timestamp,
    r.review_score
FROM orders o
LEFT JOIN order_reviews r
  ON o.order_id = r.order_id
 AND r.review_score = 5
WHERE o.order_purchase_timestamp >= '2018-03-01'
  AND o.order_purchase_timestamp <  '2018-04-01'
  AND o.order_status = 'delivered';

-- Q3: Unsold Catalog Products (Anti-Join Pattern)
-- Takeaway: The table whose missing/unmatched rows you want MUST sit on the LEFT (FROM).
SELECT
    p.product_id,
    p.product_category_name
FROM products p
LEFT JOIN order_items oi
  ON p.product_id = oi.product_id
WHERE oi.order_id IS NULL;

-- Q4: Brazil Active Geography Master List (Set Operation: UNION)
-- Takeaway: UNION deduplicates within and across both tables. UNION ALL stacks all rows
--           including duplicates (rows from customers + rows from sellers = total rows).
SELECT
    customer_city AS city,
    customer_state AS state
FROM customers
UNION
SELECT
    seller_city,
    seller_state
FROM sellers
ORDER BY state ASC, city ASC;


-- ============================================================================
-- PART B: FOODDASH 4-TABLE SANDBOX DRILLS (LEVEL 1 BASIC & LEVEL 2 MEDIUM)
-- Tables: Users, Restaurants, Orders, Reviews
-- ============================================================================

-- B1: Matching Rows Only (INNER JOIN)
-- Delivered orders with user name
SELECT
    o.order_id,
    u.user_name,
    o.amount
FROM Orders o
INNER JOIN Users u
  ON o.user_id = u.user_id
WHERE o.status = 'delivered'
ORDER BY o.order_id ASC;

-- B2: Optional Lookup (LEFT JOIN)
-- Every order with its review rating (NULL if unreviewed)
SELECT
    o.order_id,
    o.amount,
    r.rating
FROM Orders o
LEFT JOIN Reviews r
  ON o.order_id = r.order_id
ORDER BY o.order_id ASC;

-- B3: Keep All Left Rows + Zero Count Trap (LEFT JOIN + COUNT(right_col))
-- Total orders per user (0 if never ordered)
-- Takeaway: Use COUNT(o.order_id), NOT COUNT(*), or unmatched users return 1 instead of 0.
SELECT
    u.user_id,
    u.user_name,
    COUNT(o.order_id) AS total_orders
FROM Users u
LEFT JOIN Orders o
  ON u.user_id = o.user_id
GROUP BY u.user_id, u.user_name
ORDER BY u.user_id ASC;

-- B4: Never Happened / Missing Records (Anti-Join)
-- Restaurants that have never received any order
SELECT
    r.restaurant_id,
    r.restaurant_name
FROM Restaurants r
LEFT JOIN Orders o
  ON r.restaurant_id = o.restaurant_id
WHERE o.order_id IS NULL
ORDER BY r.restaurant_id ASC;

-- M1: LEFT JOIN + Right-Table Filter (ON vs. WHERE Trap)
-- Delivered orders count per user (0 if no delivered orders)
-- Takeaway: Putting o.status = 'delivered' in WHERE turns LEFT JOIN into INNER JOIN.
SELECT
    u.user_id,
    u.user_name,
    COUNT(o.order_id) AS delivered_orders
FROM Users u
LEFT JOIN Orders o
  ON u.user_id = o.user_id
 AND o.status = 'delivered'
GROUP BY u.user_id, u.user_name
ORDER BY u.user_id ASC;

-- M2: 3-Table Bridge Join (INNER JOIN Chain)
-- Delivered orders with customer name and restaurant name
SELECT
    o.order_id,
    u.user_name,
    r.restaurant_name,
    o.amount
FROM Orders o
INNER JOIN Users u
  ON o.user_id = u.user_id
INNER JOIN Restaurants r
  ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'delivered'
ORDER BY o.order_id ASC;

-- M3: Chained 3-Table LEFT JOIN
-- Average review rating per restaurant (NULL if no reviews)
SELECT
    rs.restaurant_name,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM Restaurants rs
LEFT JOIN Orders o
  ON rs.restaurant_id = o.restaurant_id
LEFT JOIN Reviews r
  ON o.order_id = r.order_id
GROUP BY rs.restaurant_id, rs.restaurant_name
ORDER BY rs.restaurant_id ASC;

-- M4: SELF JOIN (Role-Based Aliases)
-- Every user and the name of the user who referred them
-- Takeaway: Use clear role aliases (u vs. ref) so join direction never flips.
SELECT
    u.user_name,
    ref.user_name AS referrer_name
FROM Users u
LEFT JOIN Users ref
  ON u.referred_by = ref.user_id
ORDER BY u.user_id ASC;


-- ============================================================================
-- PART C: LEETCODE SQL 50 — BASIC JOINS (3)
-- ============================================================================

-- LC 1378: Replace Employee ID With The Unique Identifier
SELECT
    empuni.unique_id,
    emp.name
FROM Employees emp
LEFT JOIN EmployeeUNI empuni
  ON emp.id = empuni.id;

-- LC 1068: Product Sales Analysis I
SELECT
    p.product_name,
    s.year,
    s.price
FROM Sales s
INNER JOIN Product p
  ON s.product_id = p.product_id;

-- LC 1581: Customer Who Visited but Did Not Make Any Transactions
-- Takeaway: In an Anti-Join (WHERE right.id IS NULL), count the LEFT table key
--           (COUNT(v.visit_id)) because all right-table columns are NULL.
SELECT
    v.customer_id,
    COUNT(v.visit_id) AS count_no_trans
FROM Visits v
LEFT JOIN Transactions t
  ON v.visit_id = t.visit_id
WHERE t.transaction_id IS NULL
GROUP BY v.customer_id;


-- ============================================================================
-- QUICK REVISION CHEAT SHEET (DAY 4 JOIN TRAPS)
-- ============================================================================
-- 1. Table Placement (LEFT JOIN & Anti-Join):
--    - The master table you want to KEEP in full ALWAYS goes in FROM (left side).
--
-- 2. Right-Table Filter Placement:
--    - Keep all left rows + filter right matches : Put filter in ON (... AND right.col = val)
--    - Find missing rows (Anti-Join)             : Put right.pk IS NULL in WHERE
--    - Never put right.col = val in WHERE after LEFT JOIN (silently becomes INNER JOIN).
--
-- 3. COUNT() After LEFT JOIN:
--    - Counting MATCHES (0 if none)      : COUNT(right_table.pk)
--    - Counting UNMATCHED rows (Anti)    : COUNT(left_table.pk) or COUNT(*)
--
-- 4. SELF JOIN Direction:
--    - Name aliases by role (u = user, ref = referrer), never u1/u2.
--
-- 5. Foreign Key Mutation Order (Error 1451):
--    - DELETE : Child table first, Parent table second.
--    - INSERT : Parent table first, Child table second.
-- ============================================================================
