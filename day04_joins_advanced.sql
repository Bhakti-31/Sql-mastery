-- ============================================================================
-- Day 04 (Part 2): Advanced Join Patterns
-- Dialect: MySQL 8.0
-- Topics: CROSS JOIN Grid + LEFT JOIN, Date SELF JOIN (DATEDIFF / DATE_SUB),
--         Join Fan-Out Trap & Pre-Aggregated CTEs, 5-Step Brute-Force Method
-- Datasets: FoodDash Sandbox (Level 3: H1-H3), LeetCode SQL 50 (197, 1280)
-- ============================================================================


-- ============================================================================
-- PART A: FOODDASH 4-TABLE SANDBOX — LEVEL 3 (HARD JOIN PATTERNS)
-- Tables: Users, Restaurants, Orders, Reviews
-- ============================================================================

-- H1: CROSS JOIN Grid + LEFT JOIN (Every X with Every Y, Even If Count Is 0)
-- Order count for every (Mumbai user, restaurant) pair
-- Takeaway: CROSS JOIN never takes an ON clause; attach Events via LEFT JOIN
--           on BOTH keys and count the right table's primary key.
SELECT
    u.user_name,
    r.restaurant_name,
    COUNT(o.order_id) AS order_count
FROM Users u
CROSS JOIN Restaurants r
LEFT JOIN Orders o
  ON u.user_id = o.user_id
 AND r.restaurant_id = o.restaurant_id
WHERE u.city = 'Mumbai'
GROUP BY u.user_id, u.user_name, r.restaurant_id, r.restaurant_name
ORDER BY u.user_id ASC, r.restaurant_id ASC;

-- H2: Date SELF JOIN (Row-to-Previous-Day Comparison)
-- Orders with strictly higher amount than an order placed 1 day earlier
-- Takeaway: Use role-based aliases (today vs. yesterday) and DATEDIFF(later, earlier) = 1.
--           Use DISTINCT when multiple orders can exist on the same day.
SELECT DISTINCT
    today.order_id
FROM Orders today
INNER JOIN Orders yesterday
  ON DATEDIFF(today.order_date, yesterday.order_date) = 1
WHERE today.amount > yesterday.amount
ORDER BY today.order_id ASC;

-- H3: Join Fan-Out Trap (Pre-Aggregate Before Joining Multiple 1-to-Many Tables)
-- Every user's total delivered spend (NULL if none) and referrals count (0 if none)
-- Takeaway: Never join two independent 1-to-Many child tables directly to the same
--           parent before aggregating — rows multiply and inflate SUM/COUNT.
--           Pre-aggregate each branch to 1-row-per-user (1-to-1 grain) using CTEs.
WITH delivered_spend AS (
    SELECT
        user_id,
        SUM(amount) AS total_delivered_spend
    FROM Orders
    WHERE status = 'delivered'
    GROUP BY user_id
),
referral_counts AS (
    SELECT
        referred_by AS user_id,
        COUNT(*) AS referrals_count
    FROM Users
    WHERE referred_by IS NOT NULL
    GROUP BY referred_by
)
SELECT
    u.user_id,
    u.user_name,
    ds.total_delivered_spend,
    COALESCE(rc.referrals_count, 0) AS referrals_count
FROM Users u
LEFT JOIN delivered_spend ds
  ON u.user_id = ds.user_id
LEFT JOIN referral_counts rc
  ON u.user_id = rc.user_id
ORDER BY u.user_id ASC;


-- ============================================================================
-- PART B: LEETCODE SQL 50 — ADVANCED JOIN PATTERNS (2)
-- ============================================================================

-- LC 197: Rising Temperature (Date SELF JOIN)
-- Optimization Note: On large indexed tables, replace DATEDIFF with:
--   ON yesterday.recordDate = DATE_SUB(today.recordDate, INTERVAL 1 DAY)
SELECT
    today.id
FROM Weather today
INNER JOIN Weather yesterday
  ON DATEDIFF(today.recordDate, yesterday.recordDate) = 1
WHERE today.temperature > yesterday.temperature;

-- LC 1280: Students and Examinations (CROSS JOIN Grid + LEFT JOIN)
SELECT
    std.student_id,
    std.student_name,
    sub.subject_name,
    COUNT(exam.subject_name) AS attended_exams
FROM Students std
CROSS JOIN Subjects sub
LEFT JOIN Examinations exam
  ON std.student_id = exam.student_id
 AND sub.subject_name = exam.subject_name
GROUP BY std.student_id, std.student_name, sub.subject_name
ORDER BY std.student_id ASC, sub.subject_name ASC;


-- ============================================================================
-- QUICK REVISION CHEAT SHEET (BRUTE-FORCE & ADVANCED JOIN RULES)
-- ============================================================================
-- 5-Step SQL Brute-Force Method (Never Start Writing From SELECT):
--   1. Lock Grain     : Write 1 line — "1 row in final output = what?"
--   2. Base Skeleton  : Write FROM (+ base JOIN) and run SELECT * to verify rows.
--   3. Incremental    : Add 1 table at a time and re-run SELECT *.
--   4. Filter Check   : If WHERE drops needed 0/NULL rows, move filter to ON.
--   5. Final Polish   : Replace SELECT * with final columns, GROUP BY, ORDER BY.
--
-- Advanced Join Rules:
--   1. Grid + Events  : FROM X CROSS JOIN Y (no ON) -> LEFT JOIN Events on BOTH keys.
--   2. Date SELF JOIN : Role aliases (today/yesterday) + DATEDIFF(later, earlier) = 1.
--   3. Join Fan-Out   : Pre-aggregate each 1-to-Many table to 1-to-1 grain via CTEs
--                       before joining back to the master table.
-- ============================================================================
