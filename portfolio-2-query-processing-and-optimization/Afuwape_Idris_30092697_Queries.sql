
-- Query 1, the query to get a list of top selling product

EXPLAIN ANALYZE SELECT p.id, p.name,
       SUM(oi.quantity)                 AS units_sold,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
JOIN products p     ON p.id = oi.product_id
WHERE o.date_created >= NOW() - INTERVAL 30 DAY
  AND o.order_status <> 'cancelled'
GROUP BY p.id, p.name
ORDER BY units_sold DESC


-- Query 2, the query to get order history of a particular customer

EXPLAIN ANALYZE SELECT id, date_created, order_status, order_total
FROM orders
WHERE customer_id = 1234
ORDER BY date_created DESC
LIMIT 20;


-- Query 3, the query to calculate the monthly revenue from completed and delivered orders

EXPLAIN ANALYZE SELECT DATE_FORMAT(date_created, '%Y-%m') AS month,
       COUNT(*)                           AS delivered_orders,
       SUM(order_total)                   AS revenue
FROM orders
WHERE order_status = 'delivered'
  AND date_created >= NOW() - INTERVAL 12 MONTH
GROUP BY month
ORDER BY month;


-- Query 4, the query to search for products

EXPLAIN ANALYZE SELECT id, name, price
FROM products
WHERE MATCH(name) AGAINST('iPhone' IN BOOLEAN MODE);


-- Query 5, the query to get customers' carts that were abandoned and the number of products in the cart

EXPLAIN ANALYZE
SELECT c.id, c.name, COUNT(ci.id) AS items_in_cart
FROM cart_items ci
JOIN customers c ON c.id = ci.customer_id
LEFT JOIN (SELECT DISTINCT customer_id FROM orders
           WHERE date_created >= NOW() - INTERVAL 60 DAY) AS recent
       ON recent.customer_id = ci.customer_id
WHERE recent.customer_id IS NULL
GROUP BY c.id, c.name;


-- Query 1 (top sellers) and Query 5 (Abandoned carts) filter orders by date.
-- Leading with date_created allows a RANGE scan of recent orders only.
-- Including customer_id makes it a COVERING index for Q5's recent-buyers
-- list, so MySQL never has to read the table rows.
CREATE INDEX idx_orders_date_customer ON orders (date_created, customer_id);


-- Query 2 (order history): finds one customer's orders AND keeps them already
-- sorted by date, so MySQL can read the index backwards instead of sorting.
CREATE INDEX idx_orders_customer_date ON orders (customer_id, date_created);


-- Query 3 (monthly revenue): equality column first (order_status), then the
-- range column (date_created), then the value being summed (order_total).
-- All three columns the query needs are in the index -> covering index.
CREATE INDEX idx_orders_status_date_total ON orders (order_status, date_created, order_total);


-- Query 4 (product search): a normal B-tree index cannot be used for
-- LIKE '%word%', so a FULLTEXT index is added for word searches.
CREATE FULLTEXT INDEX ft_products_name ON products (name);

-- Refresh the optimiser's statistics so it knows about the new indexes
ANALYZE TABLE orders, products;

-- Check: list the indexes on orders and products
SHOW INDEX FROM orders;
SHOW INDEX FROM products;
