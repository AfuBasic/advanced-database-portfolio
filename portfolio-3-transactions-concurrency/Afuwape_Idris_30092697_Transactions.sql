SELECT p.id, p.name, p.price, s.available_quantity
FROM products p JOIN stock s ON s.product_id = p.id
WHERE p.id = 13;


START TRANSACTION;

-- Create the order, its item, reduce stock, record payment
INSERT INTO orders (customer_id, address_id, order_total, tax_amount, delivery_fee, order_status)
VALUES (42, 42, 0, 0, 3500, 'pending');

SET @order_id = LAST_INSERT_ID();
SET @price    = (SELECT price FROM products WHERE id = 13);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (@order_id, 13, 1, @price);

UPDATE stock
SET available_quantity = available_quantity - 1
WHERE product_id = 13;

UPDATE orders
SET tax_amount   = ROUND(@price * 0.075, 2),
    order_total  = @price + ROUND(@price * 0.075, 2) + 3500,
    order_status = 'paid'
WHERE id = @order_id;

INSERT INTO payments (order_id, amount, method, status, reference, paid_at)
SELECT @order_id, order_total, 'card', 'successful', CONCAT('DEMO-', @order_id), NOW()
FROM orders WHERE id = @order_id;

-- Save everything permanently
COMMIT;



-- Check that stock is reduced, the order, its items and payments all saved.

SELECT available_quantity FROM stock WHERE product_id = 13;

SELECT o.id AS order_id, o.order_status, o.order_total,
       oi.product_id, oi.quantity, pay.status AS payment_status, pay.reference
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
JOIN payments pay   ON pay.order_id = o.id
WHERE o.id = @order_id;


-- We commence Rollback showcase here




-- Stock before
SELECT p.id, p.name, p.price, s.available_quantity
FROM products p JOIN stock s ON s.product_id = p.id
WHERE p.id = 13;



START TRANSACTION;

INSERT INTO orders (customer_id, address_id, order_total, tax_amount, delivery_fee, order_status)
VALUES (42, 42, 0, 0, 3500, 'pending');

SET @failed_order_id = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (@failed_order_id, 13, 1, (SELECT price FROM products WHERE id = 13));

UPDATE stock
SET available_quantity = available_quantity - 1
WHERE product_id = 13;

-- Step 2.3  INSIDE the transaction: the order exists and    >>> SCREENSHOT
--           stock is already reduced (but nothing is saved yet)
SELECT @failed_order_id AS order_id,
       (SELECT COUNT(*) FROM orders WHERE id = @failed_order_id) AS order_exists,
       (SELECT available_quantity FROM stock WHERE product_id = 13) AS stock_now;

-- Step 2.4  The payment provider declines the card, so undo everything
ROLLBACK;

-- We check the ID of the failed order to show that the order was attempted but rolled back

SELECT @failed_order_id AS order_id,
       (SELECT COUNT(*) FROM orders      WHERE id = @failed_order_id)       AS order_exists,
       (SELECT COUNT(*) FROM order_items WHERE order_id = @failed_order_id) AS items_exist,
       (SELECT available_quantity FROM stock WHERE product_id = 13)         AS stock_now;
