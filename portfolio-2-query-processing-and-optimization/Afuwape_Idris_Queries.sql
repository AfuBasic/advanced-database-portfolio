
-- Query 1, the query to get a list of top-selling products

SELECT p.id, p.name,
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

SELECT id, date_created, order_status, order_total
FROM orders
WHERE customer_id = 1234
ORDER BY date_created DESC
LIMIT 20;


-- Query 3, the query to calculate the monthly revenue from completed and delivered orders

SELECT DATE_FORMAT(date_created, '%Y-%m') AS month,
       COUNT(*)                           AS delivered_orders,
       SUM(order_total)                   AS revenue
FROM orders
WHERE order_status = 'delivered'
  AND date_created >= NOW() - INTERVAL 12 MONTH
GROUP BY month
ORDER BY month;


-- Query 4, the query to search for products

SELECT id, name, price
FROM products
WHERE name LIKE '%iPhone%';


-- Query 5, the query to get customers' carts that were abandoned and the number of products in the cart

SELECT c.id, c.name, COUNT(ci.id) AS items_in_cart
FROM customers c
JOIN cart_items ci ON ci.customer_id = c.id
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.id
      AND o.date_created >= NOW() - INTERVAL 60 DAY
)
GROUP BY c.id, c.name;
















