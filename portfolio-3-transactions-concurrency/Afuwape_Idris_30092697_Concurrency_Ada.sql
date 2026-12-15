

-- This is Ada's actions


-- Check the two products we'll use: the iPhone 15 (id 2) and the PlayStation 5 (id 13)
SELECT id, name, price FROM products WHERE id IN (2, 13);


-- Halve the iPhone price but don't commit yet
START TRANSACTION;
UPDATE products SET price = 750000 WHERE id = 2;

-- Cancel the change
ROLLBACK;

-- Make the same uncommitted change again
START TRANSACTION;
UPDATE products SET price = 750000 WHERE id = 2;

-- Cancel it again
ROLLBACK;

-- Change the price and save it straight away (no transaction)
UPDATE products SET price = 1450000 WHERE id = 2;

-- Put the original price back
UPDATE products SET price = 1500000 WHERE id = 2;


-- Leave only one PlayStation 5 in stock
UPDATE stock SET available_quantity = 1 WHERE product_id = 13;
SELECT available_quantity FROM stock WHERE product_id = 13;

-- Ada starts checkout and reads the stock without locking it
START TRANSACTION;
SELECT available_quantity INTO @qty FROM stock WHERE product_id = 13;
SELECT @qty AS stock_ada_sees;

-- Ada sees 1 left, so she buys it
UPDATE stock SET available_quantity = @qty - 1 WHERE product_id = 13;
INSERT INTO orders (customer_id, address_id, order_total, tax_amount, delivery_fee, order_status, tracking_number)
VALUES (100, 100, 858500, 0, 0, 'paid', 'RACE-NO-LOCK-A');
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (LAST_INSERT_ID(), 13, 1, 858500);
COMMIT;


-- Put one PlayStation back in stock to try again with locking
UPDATE stock SET available_quantity = 1 WHERE product_id = 13;

-- Ada starts checkout, this time locking the stock row as she reads it
START TRANSACTION;
SELECT available_quantity FROM stock WHERE product_id = 13 FOR UPDATE;

-- While Bayo is still waiting, Ada buys it and commits, which releases the lock
UPDATE stock SET available_quantity = available_quantity - 1 WHERE product_id = 13;
INSERT INTO orders (customer_id, address_id, order_total, tax_amount, delivery_fee, order_status, tracking_number)
VALUES (100, 100, 858500, 0, 0, 'paid', 'RACE-LOCK-A');
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (LAST_INSERT_ID(), 13, 1, 858500);
COMMIT;


-- When you're finished, these remove the demo orders and restore the stock:
-- DELETE oi FROM order_items oi JOIN orders o ON o.id = oi.order_id WHERE o.tracking_number LIKE 'RACE-%';
-- DELETE FROM orders WHERE tracking_number LIKE 'RACE-%';
-- UPDATE stock SET available_quantity = 140 WHERE product_id = 13;
