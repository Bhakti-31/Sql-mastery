-- ============================================================================
-- Day 03: Pre-JOIN SQL Practice (DQL, DDL, DML)
-- Dialect: MySQL
-- Topics: WHERE, Operators, NULL Logic, GROUP BY, HAVING, LIMIT/OFFSET,
--         DISTINCT, LIKE, CREATE TABLE, ALTER TABLE, UPDATE, DELETE
-- ============================================================================

-- Reference Table: orders
-- Columns: order_id (INT PK), customer_id (VARCHAR), order_date (DATE),
--          city (VARCHAR), category (VARCHAR), payment_method (VARCHAR),
--          order_status (VARCHAR), order_amount (DECIMAL(10,2)),
--          discount_code (VARCHAR)


-- ============================================================================
-- PART 1: SINGLE-TABLE DQL QUERIES
-- ============================================================================

-- Q1: Operator Precedence (AND vs. OR)
-- Orders from Mumbai or Pune in 2026 with order_amount >= 1000
SELECT
    order_id,
    city,
    order_date,
    order_amount
FROM orders
WHERE (city = 'Mumbai' OR city = 'Pune')
  AND order_date BETWEEN '2026-01-01' AND '2026-12-31'
  AND order_amount >= 1000;


-- Q2: The NULL Trap
-- Delivered orders that did NOT use 'FESTIVE20' (must include NULL discount codes)
-- Takeaway: <> ignores NULL rows unless OR col IS NULL is explicitly added.
SELECT
    order_id,
    customer_id,
    discount_code
FROM orders
WHERE order_status = 'delivered'
  AND (discount_code <> 'FESTIVE20' OR discount_code IS NULL);


-- Q3: COUNT Variations
-- Per city: total orders, discounted orders, and unique customers
-- Takeaway: Do NOT add WHERE discount_code IS NOT NULL here; it breaks COUNT(*)
--           and COUNT(DISTINCT customer_id). Let COUNT(col) skip NULLs instead.
SELECT
    city,
    COUNT(*) AS total_orders,
    COUNT(discount_code) AS discounted_orders,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM orders
GROUP BY city
ORDER BY total_orders DESC;


-- Q4: WHERE vs. HAVING
-- Categories with > 50,000 delivered revenue and >= 15 delivered orders
-- Takeaway: Filter raw rows in WHERE before grouping; filter aggregates in HAVING.
SELECT
    category,
    COUNT(*) AS delivered_orders,
    SUM(order_amount) AS total_revenue
FROM orders
WHERE order_status = 'delivered'
GROUP BY category
HAVING SUM(order_amount) > 50000
   AND COUNT(*) >= 15
ORDER BY total_revenue DESC;


-- Q5: Deterministic Pagination (LIMIT + OFFSET)
-- 6th through 10th highest-value delivered orders with tie-breakers
-- Takeaway: LIMIT = rows to return (5), OFFSET = rows to skip (5).
SELECT
    order_id,
    order_date,
    order_amount
FROM orders
WHERE order_status = 'delivered'
ORDER BY order_amount DESC, order_date ASC, order_id ASC
LIMIT 5 OFFSET 5;


-- Q6: Wildcards (LIKE) + DISTINCT + NOT IN Safety
-- Unique customers with 'SAVE__' codes, excluding cancelled, returned, and NULL statuses
-- Takeaway: Never put NULL inside NOT IN (...) or the query returns 0 rows.
SELECT DISTINCT customer_id
FROM orders
WHERE discount_code LIKE 'SAVE__'
  AND order_status NOT IN ('cancelled', 'returned')
  AND order_status IS NOT NULL
ORDER BY customer_id ASC;


-- Q7: Multi-Column GROUP BY + Compound HAVING
-- (city, payment_method) pairs with >= 10 orders, avg > 2500, and max < 20000
SELECT
    city,
    payment_method,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_amount), 2) AS avg_order_amount,
    MAX(order_amount) AS max_order_amount
FROM orders
GROUP BY city, payment_method
HAVING COUNT(*) >= 10
   AND AVG(order_amount) > 2500
   AND MAX(order_amount) < 20000;


-- ============================================================================
-- PART 2: DDL & DML SCENARIOS
-- ============================================================================

-- Q8: Table Design (CREATE TABLE + Constraints)
-- Takeaway: Do not quote numeric or boolean defaults.
CREATE TABLE campaigns (
    campaign_id INT AUTO_INCREMENT PRIMARY KEY,
    promo_code VARCHAR(20) NOT NULL UNIQUE,
    discount_pct DECIMAL(5, 2) CHECK (discount_pct > 0 AND discount_pct <= 50),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- Q9: Schema Evolution (ALTER TABLE)
-- Takeaway: CHECK constraints never repeat the column name or use WHERE.
ALTER TABLE orders
ADD COLUMN delivery_fee DECIMAL(8, 2) NOT NULL DEFAULT 0.00;

ALTER TABLE orders
RENAME COLUMN payment_method TO payment_mode;

ALTER TABLE orders
ADD CONSTRAINT chk_order_amount CHECK (order_amount >= 0);


-- Q10: Safe Mutations (UPDATE & DELETE)
-- Part A: Increase order_amount by 5% for eligible pending orders
-- Takeaway: Never write UPDATE TABLE; multiply by 1.05 for a +5% increase.
UPDATE orders
SET order_amount = ROUND(order_amount * 1.05, 2)
WHERE order_status = 'pending'
  AND city = 'Nagpur'
  AND order_date < '2026-01-01'
  AND discount_code IS NULL;

-- Part B (Step 1): Read-only verification BEFORE deleting
-- Takeaway: No '=' before BETWEEN; always inspect rows with PK before DELETE.
SELECT
    order_id,
    order_status,
    order_date,
    order_amount
FROM orders
WHERE order_status = 'cancelled'
  AND order_date BETWEEN '2024-01-01' AND '2024-12-31'
  AND order_amount = 0;

-- Part B (Step 2): Run DELETE only after verifying Step 1 output
DELETE FROM orders
WHERE order_status = 'cancelled'
  AND order_date BETWEEN '2024-01-01' AND '2024-12-31'
  AND order_amount = 0;


-- ============================================================================
-- QUICK REVISION CHEAT SHEET (PRE-JOIN TRAPS)
-- ============================================================================
-- 1. NULL Logic:
--    - Keep NULLs with <>  : WHERE (col <> 'VAL' OR col IS NULL)
--    - Safe NOT IN         : WHERE col NOT IN ('A', 'B') AND col IS NOT NULL
--    - COUNT(*)            : All rows (includes NULLs)
--    - COUNT(col)          : Non-NULL rows only
--    - COUNT(DISTINCT col) : Unique non-NULL values only
--
-- 2. Pagination Formula (Rank A to Rank B):
--    - LIMIT (B - A + 1) OFFSET (A - 1)
--    - Always add a unique tie-breaker column at the end of ORDER BY.
--
-- 3. DDL vs. DML Keywords:
--    - DDL uses TABLE      : CREATE TABLE, ALTER TABLE, DROP TABLE, TRUNCATE TABLE
--    - DML omits TABLE     : INSERT INTO, UPDATE, DELETE FROM
--    - CHECK syntax        : ADD CONSTRAINT chk_name CHECK (condition)
--
-- 4. Pre-Submit Audit:
--    - Exact schema column names?
--    - Parentheses around mixed OR/AND conditions?
--    - No quotes on numbers/booleans, and no '=' before BETWEEN, IN, or LIKE?
-- ============================================================================
