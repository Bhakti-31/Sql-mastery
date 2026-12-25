-- ============================================================================
-- Day 05 (Part 1): SQL Functions & Data Cleaning (Level 1 — Basic Patterns)
-- Dialect: MySQL 8.0
-- Topics: String Standardization (TRIM, UPPER, LOWER, LEFT, SUBSTRING),
--         NULL Handling (COALESCE), Safe Date Filtering & DATEDIFF,
--         CASE WHEN Bucketing
-- Dataset: Messy_Leads Sandbox (6 rows)
-- ============================================================================


-- ============================================================================
-- SETUP: REPRODUCIBLE SANDBOX TABLE (Messy_Leads)
-- ============================================================================

DROP TABLE IF EXISTS Messy_Leads;

CREATE TABLE Messy_Leads (
    lead_id INT PRIMARY KEY,
    raw_name VARCHAR(50),
    email VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE,
    converted_date DATE,
    amount INT,
    discount INT
);

INSERT INTO Messy_Leads VALUES
(1, '  aArAv  ', 'Aarav@Gmail.COM',   'Mumbai', '2026-01-05', '2026-01-10', 1200, 100),
(2, 'DIYA',      'diya@yahoo.com',    NULL,     '2026-01-12', '2026-01-12', 800,  NULL),
(3, '  kAbIr',   'kabir@gmail.com',   'Pune',   '2026-01-25', NULL,         NULL, NULL),
(4, 'meera  ',   'Meera@Outlook.com', 'Nagpur', '2026-02-02', '2026-02-10', 450,  50),
(5, 'rOhAn',     'rohan@gmail.com',   NULL,     '2026-01-18', '2026-01-25', 1500, 0),
(6, '  sArA  ',  'sara@yahoo.com',    'Mumbai', '2026-02-14', NULL,         500,  NULL);


-- ============================================================================
-- LEVEL 1: BASIC DATA CLEANING & FUNCTION PATTERNS (F1–F4)
-- ============================================================================

-- F1: String Standardization (LeetCode 1667 Style)
-- Clean leading/trailing spaces, Proper Case name, lowercase email
-- Takeaway: SUBSTRING(TRIM(col), 2) is shorter and safer than RIGHT(..., LENGTH(...) - 1)
--           because it does not break on empty strings.
SELECT
    lead_id,
    CONCAT(
        UPPER(LEFT(TRIM(raw_name), 1)),
        LOWER(SUBSTRING(TRIM(raw_name), 2))
    ) AS clean_name,
    LOWER(TRIM(email)) AS clean_email
FROM Messy_Leads
ORDER BY lead_id ASC;

-- F2: NULL Handling + Safe Arithmetic
-- Replace missing city with 'Unknown' and safely compute amount - discount
-- Takeaway: Any arithmetic with NULL returns NULL (e.g., 800 - NULL = NULL).
--           Wrap every nullable numeric column in COALESCE(col, 0).
SELECT
    lead_id,
    COALESCE(city, 'Unknown') AS clean_city,
    COALESCE(amount, 0) - COALESCE(discount, 0) AS net_amount
FROM Messy_Leads
ORDER BY lead_id ASC;

-- F3: Date Filtering & Conversion Duration
-- Leads who signed up in January 2026 and converted (on any date)
-- Takeaway: Do NOT restrict converted_date to January if the business only asks
--           for "signed up in Jan and converted" — a Jan 25 signup converting on Feb 3
--           must still be included. Always prefer half-open date ranges (>= start AND < next_month).
SELECT
    lead_id,
    signup_date,
    converted_date,
    DATEDIFF(converted_date, signup_date) AS days_to_convert
FROM Messy_Leads
WHERE signup_date >= '2026-01-01'
  AND signup_date <  '2026-02-01'
  AND converted_date IS NOT NULL
ORDER BY lead_id ASC;

-- F4: CASE WHEN Bucketing
-- Assign spend tiers (High / Medium / Low / No Purchase)
-- Takeaway: Handle NULL explicitly first, then evaluate thresholds strictly top-down
--           (>= 1000, then >= 500, then ELSE) so decimal values like 999.50 never slip through gaps.
SELECT
    lead_id,
    amount,
    CASE
        WHEN amount IS NULL THEN 'No Purchase'
        WHEN amount >= 1000 THEN 'High'
        WHEN amount >= 500  THEN 'Medium'
        ELSE 'Low'
    END AS spend_tier
FROM Messy_Leads
ORDER BY lead_id ASC;


-- ============================================================================
-- QUICK REVISION CHEAT SHEET (DAY 5 PART 1 — CLEANING & FUNCTIONS)
-- ============================================================================
-- 1. Brute-Force Nested Functions:
--    - Never nest 3–4 functions blindly in one shot. Run layers side-by-side:
--      SELECT raw_name, TRIM(raw_name), LEFT(TRIM(raw_name), 1) FROM table;
--
-- 2. Proper Case Formula (MySQL):
--    - CONCAT(UPPER(LEFT(TRIM(col), 1)), LOWER(SUBSTRING(TRIM(col), 2)))
--
-- 3. NULL Arithmetic Rule:
--    - value +/- NULL = NULL. Always wrap nullable operands in COALESCE(col, 0).
--
-- 4. Date Filtering Rule:
--    - Use >= 'YYYY-MM-01' AND < 'YYYY-(MM+1)-01' (safe for both DATE and DATETIME).
--    - Check exact scope: filter only the date column mentioned in the prompt.
--
-- 5. CASE WHEN Rule:
--    - Evaluates top-to-bottom and stops at the FIRST true condition.
--    - Put IS NULL first, then descending thresholds (avoid BETWEEN gaps on decimals).
-- ============================================================================
