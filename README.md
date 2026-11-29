# SQL Query Optimization: Slow Query Rewrite

A sample project showing how I find and fix a slow SQL query. A report that scanned 200,000 rows is rewritten to use indexes and a cleaner structure, with the execution plan before and after. All data is fake and generated for demonstration.

**Skills shown:** reading execution plans (`EXPLAIN QUERY PLAN`), index design, rewriting correlated subqueries as joins, writing index-friendly date filters, verifying that the optimized query returns the same results.

## The business question

> What was the total spend in March 2026 for each Johor Bahru customer? Show the top 10.

## The data

| Table | Rows | Columns |
|---|---|---|
| `customers` | 5,000 | `customer_id`, `name`, `city` |
| `orders` | 200,000 | `order_id`, `customer_id`, `order_date`, `total_amount` |

## What was wrong with the slow query

| # | Problem | Why it is slow |
|---|---|---|
| 1 | `strftime('%Y-%m', order_date) = '2026-03'` | A function around the column means an index on `order_date` can never be used, so every row is checked |
| 2 | Correlated subquery in the `SELECT` list | The orders table is re-scanned once for every customer |
| 3 | No indexes on `orders` | The database has no shortcut to the rows it needs |

## What I changed

| # | Fix | Effect |
|---|---|---|
| 1 | Replaced the function with a date range: `order_date >= '2026-03-01' AND order_date < '2026-04-01'` | The index on `order_date` can now be used |
| 2 | Replaced the subquery with a `JOIN` and `GROUP BY` | Orders are read once instead of once per customer |
| 3 | Added indexes on `orders (order_date, customer_id)` and `customers (city)` | The database can search instead of scanning |

## Results

Execution plans (from `EXPLAIN QUERY PLAN`):

| | Before | After |
|---|---|---|
| Orders table | `SCAN o` (full scan, repeated per customer) | `SEARCH o USING INDEX idx_orders_date_customer` |
| Customers table | `SCAN c` | `SEARCH c USING INDEX idx_customers_city` |

Execution time (add your own measurements from your machine):

| | Time | Notes |
|---|---|---|
| Before | _20.513_ s | |
| After | __1.136___ s | |
| Improvement | __18__ x faster | Before time divided by after time |

Both versions return identical results, checked by comparing the top 10 rows.

## Screenshots

Before Plan 
<img width="460" height="140" alt="image" src="https://github.com/user-attachments/assets/f5d29dbc-c8b0-4be8-80cb-e0acd37f4826" />

Before Time
<img width="720" height="225" alt="image" src="https://github.com/user-attachments/assets/86c51c83-1d90-4e28-80c4-3f66364f8bce" />

screenshots/p2_before_plan.png
screenshots/p2_before_time.png

After Plan
<img width="474" height="116" alt="image" src="https://github.com/user-attachments/assets/d5ff1ca3-b856-47dc-bd3a-26cd67768805" />


After Time
<img width="349" height="233" alt="image" src="https://github.com/user-attachments/assets/c9622a01-2d02-4b92-bcde-d78d77636d81" />

## How to run

1. Open DB Browser for SQLite (or another SQLite client) and create a new database.
2. Run `project2_01_setup.sql`, then click **Write Changes**. This builds the fake data and can be re-run safely.
3. Open `project2_02_slow_vs_fast.sql`. Highlight one statement at a time and press **Ctrl+E**.
4. Run the Step 1 query and note the time, run the Step 2 indexes, then run the Step 3 query and compare.

To repeat the "before" test, drop the two indexes using the optional lines at the bottom of the file.

## Notes

- Written and tested for SQLite. In MySQL or PostgreSQL, the date function (`strftime`) and the recursive data generation would need small syntax changes, but the optimization ideas are the same.
- Timings vary by machine, so compare the before and after on the same computer.

## Author

Nur Munawwarah | Computer Engineering graduate with database engineering internship experience
| nurmunawwarah1@gmail.com
