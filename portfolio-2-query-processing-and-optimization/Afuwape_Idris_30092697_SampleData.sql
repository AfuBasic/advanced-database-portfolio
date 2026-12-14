-- =====================================================================
-- TunMerce: Sample Data (MySQL 8.0+)
-- MIT 8103 Advanced Database Systems, Portfolio 2
--
-- Fills every table with realistic, generated sample data so that query
-- performance and indexing can be measured on a meaningful volume:
--   10 staff, 5,000 customers, ~7,500 addresses, 8 categories,
--   1,000 products, 2,000 product images, 1,000 stock records,
--   50,000 orders, ~100,000 order items, ~52,000 payments,
--   ~6,000 cart items and ~4,000 favourites.
--
-- All names, emails, phone numbers and payments are FICTIONAL.
-- The data is generated with CRC32() so it is the same every time the
-- script runs (deterministic), without needing thousands of INSERT lines.
--
-- WARNING: this script EMPTIES all TunMerce tables before inserting.
-- Run it after Afuwape_Idris_Schema.sql. Takes about 10-60 seconds.
-- =====================================================================

USE tunmerce_db;

-- ---------------------------------------------------------------------
-- 0. Empty all tables (foreign key checks off only while truncating)
-- ---------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE payments;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE cart_items;
TRUNCATE TABLE favorite_products;
TRUNCATE TABLE stock;
TRUNCATE TABLE product_images;
TRUNCATE TABLE products;
TRUNCATE TABLE addresses;
TRUNCATE TABLE staff;
TRUNCATE TABLE customers;
TRUNCATE TABLE product_categories;
TRUNCATE TABLE auth;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------
-- Helper tables: a list of numbers 1..100,000 used to generate rows.
-- They are dropped at the end of the script.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS _digits;
DROP TABLE IF EXISTS _numbers;
DROP TABLE IF EXISTS _base_products;

CREATE TABLE _digits (d INT PRIMARY KEY);
INSERT INTO _digits VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);

CREATE TABLE _numbers (n INT PRIMARY KEY);
INSERT INTO _numbers (n)
SELECT a.d + b.d*10 + c.d*100 + d.d*1000 + e.d*10000 + 1
FROM _digits a, _digits b, _digits c, _digits d, _digits e;


-- =====================================================================
-- 1. Product categories (from the TunMerce case study)
-- =====================================================================
INSERT INTO product_categories (id, category_name) VALUES
 (1, 'Mobile Devices'),
 (2, 'Mobile Accessories'),
 (3, 'Computing Devices'),
 (4, 'Gaming Consoles'),
 (5, 'Gaming Accessories'),
 (6, 'Clothing'),
 (7, 'Footwear'),
 (8, 'Children''s Toys');


-- =====================================================================
-- 2. Logins (auth): 10 staff (ids 1-10), then 5,000 customers (ids 11-5010)
--    password_hash holds a fake hash-shaped value, never a real password.
-- =====================================================================
INSERT INTO auth (id, email, password_hash, user_type)
SELECT n,
       CONCAT('staff', n, '@tunmerce.example'),
       CONCAT('$2b$12$', SUBSTRING(SHA2(CONCAT('staff-pw-', n), 256), 1, 53)),
       'staff'
FROM _numbers WHERE n <= 10;

INSERT INTO auth (id, email, password_hash, user_type, date_created)
SELECT n + 10,
       LOWER(CONCAT(
         ELT(1 + CRC32(CONCAT('fn', n)) % 30,
             'Ada','Chinedu','Tunde','Ngozi','Emeka','Funmi','Ibrahim','Aisha','Segun','Kemi',
             'Obinna','Zainab','Yusuf','Bola','Chioma','Uche','Femi','Halima','Kunle','Amaka',
             'Musa','Bisi','Ifeanyi','Hauwa','Dayo','Nkechi','Sani','Tolu','Ebuka','Ronke'),
         '.',
         ELT(1 + CRC32(CONCAT('ln', n)) % 30,
             'Okafor','Adeyemi','Bello','Eze','Ibrahim','Okonkwo','Balogun','Abubakar','Nwosu','Adebayo',
             'Ogunleye','Mohammed','Obi','Akinola','Usman','Chukwu','Afolabi','Lawal','Onyeka','Ojo',
             'Danjuma','Okeke','Salami','Nnamdi','Bakare','Ekwueme','Garba','Olawale','Agu','Fashola'),
         n, '@mail.example')),
       CONCAT('$2b$12$', SUBSTRING(SHA2(CONCAT('cust-pw-', n), 256), 1, 53)),
       'customer',
       NOW() - INTERVAL (760 + CRC32(CONCAT('cd', n)) % 400) DAY
FROM _numbers WHERE n <= 5000;


-- =====================================================================
-- 3. Staff (10)
-- =====================================================================
INSERT INTO staff (id, name, auth_id, role)
SELECT n,
       ELT(n, 'Adaeze Nwankwo','Babatunde Ojo','Fatima Sule','Gbenga Alade','Ifeoma Uzo',
              'Jide Coker','Khadija Bala','Lanre Oni','Mercy Edet','Nnamdi Ike'),
       n,
       CASE WHEN n <= 2 THEN 'admin'
            WHEN n <= 7 THEN 'inventory_manager'
            ELSE 'customer_support' END
FROM _numbers WHERE n <= 10;


-- =====================================================================
-- 4. Customers (5,000). Customer n uses login n + 10.
-- =====================================================================
INSERT INTO customers (id, name, phone, auth_id, date_created)
SELECT n,
       CONCAT(
         ELT(1 + CRC32(CONCAT('fn', n)) % 30,
             'Ada','Chinedu','Tunde','Ngozi','Emeka','Funmi','Ibrahim','Aisha','Segun','Kemi',
             'Obinna','Zainab','Yusuf','Bola','Chioma','Uche','Femi','Halima','Kunle','Amaka',
             'Musa','Bisi','Ifeanyi','Hauwa','Dayo','Nkechi','Sani','Tolu','Ebuka','Ronke'),
         ' ',
         ELT(1 + CRC32(CONCAT('ln', n)) % 30,
             'Okafor','Adeyemi','Bello','Eze','Ibrahim','Okonkwo','Balogun','Abubakar','Nwosu','Adebayo',
             'Ogunleye','Mohammed','Obi','Akinola','Usman','Chukwu','Afolabi','Lawal','Onyeka','Ojo',
             'Danjuma','Okeke','Salami','Nnamdi','Bakare','Ekwueme','Garba','Olawale','Agu','Fashola')),
       CONCAT(ELT(1 + CRC32(CONCAT('pp', n)) % 4, '080','081','070','090'),
              LPAD(CRC32(CONCAT('ph', n)) % 100000000, 8, '0')),
       n + 10,
       NOW() - INTERVAL (760 + CRC32(CONCAT('cd', n)) % 400) DAY
FROM _numbers WHERE n <= 5000;


-- =====================================================================
-- 5. Addresses: every customer gets a default address (address id =
--    customer id); every second customer also gets a second address.
-- =====================================================================
INSERT INTO addresses (id, customer_id, block_number, street, city, state, country, is_default)
SELECT n, n,
       IF(CRC32(CONCAT('bk', n)) % 4 = 0, CONCAT('Block ', 1 + CRC32(CONCAT('bn', n)) % 40), NULL),
       CONCAT(1 + CRC32(CONCAT('sn', n)) % 150, ' ',
              ELT(1 + CRC32(CONCAT('st', n)) % 12,
                  'Allen','Adeola Odeku','Awolowo','Herbert Macaulay','Ahmadu Bello','Aminu Kano',
                  'Ogui','Aba','Ring','Murtala Mohammed','Okpara','Ikwerre'),
              ' ',
              ELT(1 + CRC32(CONCAT('sx', n)) % 4, 'Street','Road','Avenue','Crescent')),
       ELT(1 + CRC32(CONCAT('loc', n)) % 14,
           'Ikeja','Lekki','Surulere','Yaba','Abuja','Port Harcourt','Ibadan','Kano',
           'Enugu','Kaduna','Benin City','Warri','Abeokuta','Onitsha'),
       ELT(1 + CRC32(CONCAT('loc', n)) % 14,
           'Lagos','Lagos','Lagos','Lagos','FCT','Rivers','Oyo','Kano',
           'Enugu','Kaduna','Edo','Delta','Ogun','Anambra'),
       'Nigeria',
       TRUE
FROM _numbers WHERE n <= 5000;

-- Second addresses: customer 2k gets address id 5000 + k
INSERT INTO addresses (id, customer_id, block_number, street, city, state, country, is_default)
SELECT 5000 + n DIV 2, n,
       NULL,
       CONCAT(1 + CRC32(CONCAT('sn2', n)) % 150, ' ',
              ELT(1 + CRC32(CONCAT('st2', n)) % 12,
                  'Allen','Adeola Odeku','Awolowo','Herbert Macaulay','Ahmadu Bello','Aminu Kano',
                  'Ogui','Aba','Ring','Murtala Mohammed','Okpara','Ikwerre'),
              ' Road'),
       ELT(1 + CRC32(CONCAT('loc2', n)) % 6, 'Ikeja','Lekki','Abuja','Ibadan','Port Harcourt','Enugu'),
       ELT(1 + CRC32(CONCAT('loc2', n)) % 6, 'Lagos','Lagos','FCT','Oyo','Rivers','Enugu'),
       'Nigeria',
       FALSE
FROM _numbers WHERE n <= 5000 AND n % 2 = 0;


-- =====================================================================
-- 6. Products (1,000): 32 base products x variants, with category-specific
--    JSON attributes. Prices are in Naira.
-- =====================================================================
CREATE TABLE _base_products (
    id INT PRIMARY KEY, category_id INT, base_name VARCHAR(100), brand VARCHAR(100), base_price INT
);
INSERT INTO _base_products VALUES
 ( 1,1,'Galaxy A15','Samsung',185000), ( 2,1,'iPhone 15','Apple',1250000),
 ( 3,1,'Redmi Note 13','Xiaomi',230000), ( 4,1,'Spark 20','Tecno',145000),
 ( 5,2,'Fast Charger 25W','Oraimo',9500), ( 6,2,'Power Bank 20000mAh','Oraimo',24000),
 ( 7,2,'Phone Case','Generic',4500), ( 8,2,'Wireless Earbuds','Oraimo',18500),
 ( 9,3,'IdeaPad Slim 3','Lenovo',520000), (10,3,'MacBook Air M2','Apple',1450000),
 (11,3,'Pavilion 15','HP',610000), (12,3,'Galaxy Tab A9','Samsung',260000),
 (13,4,'PlayStation 5','Sony',850000), (14,4,'Xbox Series S','Microsoft',520000),
 (15,4,'Switch OLED','Nintendo',480000), (16,4,'PlayStation Portal','Sony',330000),
 (17,5,'DualSense Controller','Sony',85000), (18,5,'Gaming Headset','HyperX',65000),
 (19,5,'Xbox Wireless Controller','Microsoft',70000), (20,5,'Gaming Mouse','Logitech',38000),
 (21,6,'Ankara Shirt','TunMerce Basics',15000), (22,6,'Polo T-Shirt','TunMerce Basics',9000),
 (23,6,'Denim Jeans','Levi''s',35000), (24,6,'Hoodie','TunMerce Basics',22000),
 (25,7,'Air Max Sneakers','Nike',95000), (26,7,'Leather Sandals','Generic',18000),
 (27,7,'Running Shoes','Adidas',75000), (28,7,'Loafers','Clarks',55000),
 (29,8,'City Set','Lego',45000), (30,8,'Remote Control Car','Generic',25000),
 (31,8,'Building Blocks 100pc','Generic',12000), (32,8,'Doll House','Generic',38000);

INSERT INTO products (id, name, category_id, description, brand, attributes, price, added_by, date_created)
SELECT x.n,
       CONCAT(b.brand, ' ', b.base_name, ' - ', x.colour, ' (TM', LPAD(x.n, 4, '0'), ')'),
       b.category_id,
       CONCAT(b.brand, ' ', b.base_name, ' in ', LOWER(x.colour), '. Sold by TunMerce with nationwide delivery.'),
       b.brand,
       CASE b.category_id
         WHEN 1 THEN JSON_OBJECT('colour', x.colour, 'storage_gb', CAST(ELT(1 + x.h % 3, 64, 128, 256) AS UNSIGNED), 'ram_gb', CAST(ELT(1 + x.h % 3, 4, 6, 8) AS UNSIGNED))
         WHEN 2 THEN JSON_OBJECT('colour', x.colour, 'compatible_with', ELT(1 + x.h % 3, 'Android', 'iPhone', 'Universal'))
         WHEN 3 THEN JSON_OBJECT('ram_gb', CAST(ELT(1 + x.h % 3, 8, 16, 32) AS UNSIGNED), 'storage_gb', CAST(ELT(1 + x.h % 3, 256, 512, 1024) AS UNSIGNED), 'screen_inches', CAST(ELT(1 + x.h % 3, 11, 14, 15.6) AS DECIMAL(4,1)))
         WHEN 4 THEN JSON_OBJECT('storage_gb', CAST(ELT(1 + x.h % 2, 512, 1024) AS UNSIGNED), 'edition', ELT(1 + x.h % 2, 'Standard', 'Digital'))
         WHEN 5 THEN JSON_OBJECT('colour', x.colour, 'platform', ELT(1 + x.h % 3, 'PlayStation', 'Xbox', 'PC'))
         WHEN 6 THEN JSON_OBJECT('colour', x.colour, 'size', ELT(1 + x.h % 4, 'S', 'M', 'L', 'XL'), 'material', ELT(1 + x.h % 2, 'Cotton', 'Polyester'))
         WHEN 7 THEN JSON_OBJECT('colour', x.colour, 'size_eu', 38 + x.h % 9)
         ELSE        JSON_OBJECT('age_range', ELT(1 + x.h % 3, '3-5', '6-8', '9-12'), 'battery_required', IF(x.h % 2 = 0, TRUE, FALSE))
       END,
       ROUND(b.base_price * (0.85 + (x.h % 40) / 100), -2),
       3 + x.n % 5,                                   -- added by an inventory manager (staff 3-7)
       NOW() - INTERVAL (740 + x.h % 300) DAY
FROM (
    SELECT n,
           CRC32(CONCAT('prod', n)) AS h,
           ELT(1 + CEIL(n / 32) % 8, 'Black','White','Blue','Red','Grey','Green','Gold','Silver') AS colour
    FROM _numbers WHERE n <= 1000
) AS x
JOIN _base_products b ON b.id = 1 + (x.n - 1) % 32;


-- =====================================================================
-- 7. Product images (2 per product) and stock (1 per product)
-- =====================================================================
INSERT INTO product_images (product_id, image_source, is_product_graphic)
SELECT p.n, CONCAT('https://cdn.tunmerce.example/products/', p.n, '-', k.n, '.jpg'), k.n = 1
FROM _numbers p JOIN _numbers k ON k.n <= 2
WHERE p.n <= 1000;

INSERT INTO stock (product_id, available_quantity, last_stock_qty, stocked_by)
SELECT n,
       IF(CRC32(CONCAT('lo', n)) % 20 = 0, CRC32(CONCAT('sq', n)) % 10, CRC32(CONCAT('sq', n)) % 400),
       50 + CRC32(CONCAT('ls', n)) % 300,
       3 + n % 5
FROM _numbers WHERE n <= 1000;


-- =====================================================================
-- 8. Orders (50,000) spread over the last two years.
--    Older orders are mostly delivered; recent ones are still in progress.
-- =====================================================================
INSERT INTO orders (id, customer_id, address_id, order_total, tax_amount, delivery_fee,
                    order_status, courier_name, tracking_number, delivered_at,
                    date_created, date_modified)
SELECT o.n, o.cust,
       IF(o.cust % 2 = 0 AND o.h % 3 = 0, 5000 + o.cust DIV 2, o.cust),
       0, 0,
       ELT(1 + o.h % 3, 2000, 3500, 5000),
       o.status,
       IF(o.status IN ('shipped','delivered'),
          ELT(1 + o.h % 4, 'GIG Logistics', 'DHL', 'Kwik Delivery', 'Sendbox'), NULL),
       IF(o.status IN ('shipped','delivered'), CONCAT('TRK', LPAD(o.n, 8, '0')), NULL),
       IF(o.status = 'delivered', o.created + INTERVAL (2 + o.h % 5) DAY, NULL),
       o.created,
       o.created
FROM (
    SELECT n,
           1 + CRC32(CONCAT('oc', n)) % 5000 AS cust,
           CRC32(CONCAT('oh', n)) AS h,
           NOW() - INTERVAL (CRC32(CONCAT('od', n)) % 730) DAY
                 - INTERVAL (CRC32(CONCAT('om', n)) % 1440) MINUTE AS created,
           CASE
             WHEN CRC32(CONCAT('od', n)) % 730 > 10
               THEN IF(CRC32(CONCAT('os', n)) % 100 < 6, 'cancelled', 'delivered')
             ELSE ELT(1 + CRC32(CONCAT('os', n)) % 5, 'pending', 'paid', 'processing', 'shipped', 'delivered')
           END AS status
    FROM _numbers WHERE n <= 50000
) AS o;


-- =====================================================================
-- 9. Order items: 1-3 different products per order (~100,000 rows).
--    Popularity is skewed so some products sell far more than others.
--    unit_price = the product's price at the time of purchase.
-- =====================================================================
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT o.id, p.id, q.qty, p.price
FROM orders o
JOIN _numbers k ON k.n <= 1 + CRC32(CONCAT('ni', o.id)) % 3
JOIN LATERAL (
    SELECT 1 + (FLOOR(POW(CRC32(CONCAT('pi', o.id)) % 1000, 2) / 1000) + (k.n - 1) * 337) % 1000 AS pid,
           1 + IF(CRC32(CONCAT('q', o.id, '-', k.n)) % 10 < 8, 0, CRC32(CONCAT('q2', o.id)) % 3) AS qty
) AS q
JOIN products p ON p.id = q.pid;

-- Work out each order's tax (7.5% VAT) and total from its items
UPDATE orders o
JOIN (SELECT order_id, SUM(quantity * unit_price) AS subtotal
      FROM order_items GROUP BY order_id) t ON t.order_id = o.id
SET o.tax_amount    = ROUND(t.subtotal * 0.075, 2),
    o.order_total   = t.subtotal + ROUND(t.subtotal * 0.075, 2) + o.delivery_fee,
    o.date_modified = o.date_created;


-- =====================================================================
-- 10. Payments: about 8% of orders have a failed attempt before the
--     successful one. Cancelled orders are refunded.
-- =====================================================================
INSERT INTO payments (order_id, amount, method, status, reference, paid_at, date_created, date_modified)
SELECT id, order_total,
       ELT(1 + CRC32(CONCAT('pm', id)) % 4, 'card', 'bank_transfer', 'ussd', 'wallet'),
       'failed',
       CONCAT('TMC-', LPAD(id, 6, '0'), '-1'),
       NULL, date_created, date_created
FROM orders
WHERE CRC32(CONCAT('pf', id)) % 100 < 8 AND order_status <> 'pending';

INSERT INTO payments (order_id, amount, method, status, reference, paid_at, date_created, date_modified)
SELECT id, order_total,
       ELT(1 + CRC32(CONCAT('pm', id)) % 5, 'card', 'bank_transfer', 'ussd', 'wallet', 'pay_on_delivery'),
       CASE order_status WHEN 'pending' THEN 'pending' WHEN 'cancelled' THEN 'refunded' ELSE 'successful' END,
       CONCAT('TMC-', LPAD(id, 6, '0'), '-2'),
       IF(order_status = 'pending', NULL, date_created + INTERVAL 5 MINUTE),
       date_created, date_created
FROM orders;


-- =====================================================================
-- 11. Cart items (abandoned carts) and favourites
-- =====================================================================
INSERT INTO cart_items (customer_id, product_id, quantity, date_created, date_modified)
SELECT c.n,
       1 + (CRC32(CONCAT('ca', c.n)) % 1000 + (k.n - 1) * 337) % 1000,
       1 + CRC32(CONCAT('cq', c.n, k.n)) % 2,
       NOW() - INTERVAL (CRC32(CONCAT('cdt', c.n)) % 60) DAY,
       NOW() - INTERVAL (CRC32(CONCAT('cdt', c.n)) % 60) DAY
FROM _numbers c
JOIN _numbers k ON k.n <= 1 + CRC32(CONCAT('ck', c.n)) % 3
WHERE c.n <= 5000 AND c.n % 5 IN (0, 1, 2);

INSERT INTO favorite_products (customer_id, product_id, date_created, date_modified)
SELECT c.n,
       1 + (CRC32(CONCAT('fv', c.n)) % 1000 + (k.n - 1) * 251) % 1000,
       NOW() - INTERVAL (CRC32(CONCAT('fd', c.n, k.n)) % 365) DAY,
       NOW() - INTERVAL (CRC32(CONCAT('fd', c.n, k.n)) % 365) DAY
FROM _numbers c
JOIN _numbers k ON k.n <= 1 + CRC32(CONCAT('fk', c.n)) % 4
WHERE c.n <= 5000 AND c.n % 3 = 0;


-- =====================================================================
-- Clean up helper tables and refresh the optimiser's statistics
-- =====================================================================
DROP TABLE _base_products;
DROP TABLE _numbers;
DROP TABLE _digits;

ANALYZE TABLE auth, staff, customers, addresses, product_categories, products,
              product_images, stock, orders, order_items, payments,
              cart_items, favorite_products;

-- Check: row count in every table
SELECT 'auth' AS table_name, COUNT(*) AS row_count FROM auth
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'addresses', COUNT(*) FROM addresses
UNION ALL SELECT 'product_categories', COUNT(*) FROM product_categories
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'product_images', COUNT(*) FROM product_images
UNION ALL SELECT 'stock', COUNT(*) FROM stock
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'cart_items', COUNT(*) FROM cart_items
UNION ALL SELECT 'favorite_products', COUNT(*) FROM favorite_products;
