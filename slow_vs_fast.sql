-- =====================================================================
-- SAMPLE PROJECT 2: Slow Query Rewrite (queries)
-- Run project2_01_setup.sql first, then Write Changes.
-- Business question: total spend in March 2026 per Johor Bahru customer.
-- Highlight ONE statement at a time and press Ctrl+E.
-- =====================================================================

-- ---------------------------------------------------------------------
-- STEP 1: THE SLOW VERSION (before)
-- Problems:
--   a) strftime() wraps order_date, so an index on order_date could
--      never be used (the database must check every row).
--   b) The correlated subquery re-scans orders for every customer.
--   c) There is no index on orders at all yet.
-- ---------------------------------------------------------------------
SELECT c.customer_id,
       c.name,
       (SELECT SUM(o.total_amount)
        FROM orders o
        WHERE o.customer_id = c.customer_id
          AND strftime('%Y-%m', o.order_date) = '2026-03') AS march_spend
FROM customers c
WHERE c.city = 'Johor Bahru'
ORDER BY march_spend DESC
LIMIT 10;

-- See HOW the database runs it (look for "SCAN orders" = slow):
EXPLAIN QUERY PLAN
SELECT c.customer_id,
       c.name,
       (SELECT SUM(o.total_amount)
        FROM orders o
        WHERE o.customer_id = c.customer_id
          AND strftime('%Y-%m', o.order_date) = '2026-03') AS march_spend
FROM customers c
WHERE c.city = 'Johor Bahru'
ORDER BY march_spend DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- STEP 2: ADD INDEXES
-- ---------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_orders_date_customer
    ON orders (order_date, customer_id);

CREATE INDEX IF NOT EXISTS idx_customers_city
    ON customers (city);

-- ---------------------------------------------------------------------
-- STEP 3: THE FAST VERSION (after)
-- Fixes:
--   a) A plain date range instead of a function on the column, so the
--      index on order_date can be used.
--   b) One JOIN + GROUP BY instead of a subquery per customer.
--   c) Indexes added in Step 2.
-- ---------------------------------------------------------------------
SELECT c.customer_id,
       c.name,
       SUM(o.total_amount) AS march_spend
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = 'Johor Bahru'
  AND o.order_date >= '2026-03-01'
  AND o.order_date <  '2026-04-01'
GROUP BY c.customer_id, c.name
ORDER BY march_spend DESC
LIMIT 10;

-- See the new plan (look for "SEARCH orders USING INDEX"):
EXPLAIN QUERY PLAN
SELECT c.customer_id,
       c.name,
       SUM(o.total_amount) AS march_spend
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = 'Johor Bahru'
  AND o.order_date >= '2026-03-01'
  AND o.order_date <  '2026-04-01'
GROUP BY c.customer_id, c.name
ORDER BY march_spend DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- OPTIONAL: undo the indexes to repeat the "before" test
-- ---------------------------------------------------------------------
-- DROP INDEX IF EXISTS idx_orders_date_customer;
-- DROP INDEX IF EXISTS idx_customers_city;
