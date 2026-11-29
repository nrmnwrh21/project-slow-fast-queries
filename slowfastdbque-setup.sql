-- =====================================================================
-- SAMPLE PROJECT 2: Slow Query Rewrite (setup)
-- Builds a larger fake dataset: 5,000 customers and 200,000 orders.
-- Written for SQLite (DB Browser for SQLite). Fake data only.
-- Safe to re-run.
-- =====================================================================

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    name         TEXT NOT NULL,
    city         TEXT NOT NULL
);

CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date    TEXT NOT NULL,        -- format YYYY-MM-DD
    total_amount  NUMERIC NOT NULL
);

-- 5,000 customers spread over 5 cities
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 5000
)
INSERT INTO customers (customer_id, name, city)
SELECT n,
       'Customer ' || n,
       CASE n % 5
            WHEN 0 THEN 'Johor Bahru'
            WHEN 1 THEN 'Kuala Lumpur'
            WHEN 2 THEN 'Penang'
            WHEN 3 THEN 'Melaka'
            ELSE 'Ipoh'
       END
FROM seq;

-- 200,000 orders over roughly two years (2025-01-01 onwards)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 200000
)
INSERT INTO orders (order_id, customer_id, order_date, total_amount)
SELECT n,
       (n * 7919) % 5000 + 1,
       date('2025-01-01', '+' || (n % 730) || ' days'),
       ROUND(10 + (n * 37 % 49000) / 100.0, 2)
FROM seq;

-- Sanity check (expect 5000 and 200000)
SELECT (SELECT COUNT(*) FROM customers) AS customers,
       (SELECT COUNT(*) FROM orders)    AS orders;
