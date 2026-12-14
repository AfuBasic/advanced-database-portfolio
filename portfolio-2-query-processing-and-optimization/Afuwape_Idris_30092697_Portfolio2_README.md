# Portfolio 2: Query Processing and Optimisation

TunMerce's five most common business queries, measured before and after optimisation in MySQL 8.4.6 on a dataset of 50,000 orders and about 100,000 order items.

## What's in this folder

- `Afuwape_Idris_30092697_SampleData.sql`: generates the sample data (about 230,000 rows across all 13 tables)
- `Afuwape_Idris_30092697_Queries.sql`: the five sample queries to mimic what Tunmerce does with their data, and the queries to add indexes
- `results/`: screenshots of each query's results
- `plans/`: `EXPLAIN` screenshots, `EXPLAIN ANALYZE` output, before and after, and `EXPLAIN ANALYZE` after indexing output `txt` files for each query

## How it was done

1. Loaded the sample data and refreshed the optimizer's statistics with `ANALYZE TABLE`.
2. Ran each query and recorded its execution plan with `EXPLAIN` (the estimated plan) and `EXPLAIN ANALYZE` (the actual time and rows read). Each query was run 2–3 times first, so timings were not distorted by a cold cache.
3. Added indexes chosen for each query's `WHERE`, `ORDER BY` and selected columns, and rewrote two queries.
4. Re-ran the plans and compared the results.

MySQL uses a **cost-based optimiser (CBO)**: it estimates the cost of several possible plans using statistics (table sizes, index availability, selectivity) and picks the cheapest (Study Session 4, section 4.1.2.2).

## Results

*(Fill in the times from your own `EXPLAIN ANALYZE` output. They are the "actual time" of the top line of each plan, in milliseconds.)*

| Query | Technique | Before | After 
|---|---|---|---|
| Q1 Top sellers, 30 days | Index on the filter column (selection pushdown) | Full table scan, 50,000 orders read | Index range scan, about 2,100 orders read |
| Q2 Customer order history | Composite index removes a sort | Index lookup + extra sort step | Backward index scan, no sort |
| Q3 Monthly revenue | Covering index | Full table scan, 50,000 rows | Covering index range scan (`Using index`), about 23,000 index entries, no table access |
| Q4 Product search | Index type (B-tree vs FULLTEXT) + query rewrite | Full table scan of all products (`LIKE '%iPhone%'`) | Full-text index search, 32 matches read directly |
| Q5 Abandoned carts | Subquery flattening + query rewriting | Anti-join, but all 50,000 orders scanned | Covering index range scan, about 4,200 orders read |

## Analysis

**Q1: index on the filter column.** Without an index on `date_created`, MySQL had to read all 50,000 orders and then discard those older than 30 days. With `idx_orders_date_customer`, it jumps straight to the recent orders with a range scan, reading a very small percentage of the table.

**Q2: composite index.** MySQL already had an index on `customer_id`, created automatically for the foreign key, so finding one customer's orders was already fast. But it then needed an extra **sort** step to order them by date. The composite index `(customer_id, date_created)` stores each customer's orders already in date order, so MySQL reads the index backwards and the sort disappears. The gain is small here (a customer has few orders) but grows with order volume.

**Q3: covering index.** The index `(order_status, date_created, order_total)` contains *every* column the query uses, so MySQL answers it from the index alone without reading the table (`Using index`). The column order matters: the equality condition (`order_status = 'delivered'`) comes first, then the range (`date_created`), then the value being summed.

**Q4: choosing the right index type.** A normal B-tree index sorts names from their first letter, so it cannot help with `LIKE '%iPhone%'`, where the search word could be anywhere in the name. Adding an index on `name` would not change the plan. A FULLTEXT index indexes individual words, and rewriting the query to `MATCH(name) AGAINST('iPhone')` lets MySQL find the 32 matching products directly. This matters most as the catalogue grows.

**Q5: subquery flattening and query rewriting.** The plan showed that MySQL's optimiser had **already flattened** the `NOT EXISTS` subquery into an anti-join by itself (a technique from course page 102), but it still scanned every order to find recent buyers. Rewriting the query as a `LEFT JOIN` to a derived table of recent buyers let it use the covering index `(date_created, customer_id)` and read only the last 60 days of orders. Both versions return the same 1,240 customers, which the check at the end of the queries file confirms.

## Trade-offs

Indexes are not free. Each one takes storage space and must be updated on every `INSERT` and `UPDATE`, which slows writes slightly. For TunMerce, orders are read (reports, order history, dashboards) far more often than they are written, so these four indexes are worth it. The timings are also small in absolute terms (milliseconds), because 50,000 orders still fits in memory. The **rows read** column is the more reliable evidence: as TunMerce grows to millions of orders, full table scans grow with it, while index range scans stay small.
