

-- This is Bayo's Actions

-- Allow this session to wait up to 2 minutes for a lock
SET SESSION innodb_lock_wait_timeout = 120;


-- Use the loosest isolation level and check the iPhone price (1,500,000)
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;

-- A hasn't committed, but B already sees 750,000. That's a dirty read
SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;

-- A rolled back, so the price is 1,500,000 again. B saw a price that never really existed
SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;

-- Switch to READ COMMITTED
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Same uncommitted change in A, but B still sees 1,500,000. No dirty read
SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;

-- Start a transaction and read the price (1,500,000)
START TRANSACTION;
SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;

-- A committed a new price. Reading again in the same transaction now gives 1,450,000:
-- a non-repeatable read
SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;
COMMIT;

-- Switch to REPEATABLE READ (MySQL's default), start a transaction and read (1,450,000)
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;

-- A changed the price back and committed, but B still sees 1,450,000 because the
-- transaction keeps the same snapshot. After COMMIT, B sees the current price
SELECT @@transaction_isolation AS my_isolation_level, price FROM products WHERE id = 2;
COMMIT;
SELECT price FROM products WHERE id = 2;


-- Bayo starts checkout at the same moment as Ada and also sees 1 left
START TRANSACTION;
SELECT available_quantity INTO @qty FROM stock WHERE product_id = 13;
SELECT @qty AS stock_bayo_sees;

-- Ada already bought it, but Bayo's checkout still thinks there's 1, so it sells it to him too
UPDATE stock SET available_quantity = @qty - 1 WHERE product_id = 13;
INSERT INTO orders (customer_id, address_id, order_total, tax_amount, delivery_fee, order_status, tracking_number)
VALUES (200, 200, 858500, 0, 0, 'paid', 'RACE-NO-LOCK-B');
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (LAST_INSERT_ID(), 13, 1, 858500);
COMMIT;

-- Two orders for one PlayStation, yet stock shows 0. Ada's update was lost
SELECT o.tracking_number, o.customer_id, oi.product_id, oi.quantity
FROM orders o JOIN order_items oi ON oi.order_id = o.id
WHERE o.tracking_number LIKE 'RACE-NO-LOCK-%';
SELECT available_quantity AS stock_left FROM stock WHERE product_id = 13;


-- Bayo's checkout also tries to lock the row, so this waits with no result
-- until Ada commits, then returns 0
START TRANSACTION;
SELECT available_quantity FROM stock WHERE product_id = 13 FOR UPDATE;

-- Stock is 0, so Bayo is told it's sold out and nothing is saved
ROLLBACK;

-- Only one order this time, and stock is 0. The lock made the checkouts take turns
SELECT o.tracking_number, o.customer_id, oi.product_id, oi.quantity
FROM orders o JOIN order_items oi ON oi.order_id = o.id
WHERE o.tracking_number LIKE 'RACE-LOCK-%';
SELECT available_quantity AS stock_left FROM stock WHERE product_id = 13;
