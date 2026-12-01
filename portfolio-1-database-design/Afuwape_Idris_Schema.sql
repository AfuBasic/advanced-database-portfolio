-- Tunmerce Relational Schema 
-- We're using MYSQL 8.4.6

-- First we create the database, but we also have to check if it exists to avoid errors.

CREATE DATABASE IF NOT EXISTS tunmerce_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
    
-- Then we switch our working environment to the DB to ensure we're running our queries in the right Database


USE tunmerce_db;


-- =====================================================================================================================


-- First, we do a clean up to ensure all our schemas don't exist initially

-- ----------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS cart_items;
DROP TABLE IF EXISTS favorite_products;
DROP TABLE IF EXISTS stock;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS addresses;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS product_categories;
DROP TABLE IF EXISTS auth;


-- =====================================================================================================================

-- Now we create the tables or schemas

-- =====================================================================================================================



-- We create the auth table, this hold login credentials for both our customers and staffs.
-- Please note that password hashing is done application side before being saved, so we're not hashing password inside of MySQL

CREATE TABLE auth (
	id 				INT AUTO_INCREMENT PRIMARY KEY,
	 email				VARCHAR(255) NOT NULL,
	 password			VARCHAR(255) NOT NULL,
	 user_type		ENUM('customer', 'staff') NOT NULL DEFAULT 'customer', -- To ensure if the creator forgets, we provide a default value.
	 date_created		DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	 date_modified	DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	 CONSTRAINT user_tunmerce_auth_email UNIQUE(email) -- We are using our own unique constraint naming for easy error tracing.
	 
);



-- Product Categories: We use this to ensure the database system is able to handle unlimited amount of categories of products


CREATE TABLE product_categories (
    id				INT AUTO_INCREMENT PRIMARY KEY,
    category_name	VARCHAR(100) NOT NULL,
    date_created	DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modified	DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT tunmerce_product_category_name UNIQUE (category_name) -- Ensuring a category name isn't used twice to avoid confusion
);



-- Customers: We're now making the customers schema and will link it to the auth table, one customer has exactly one login 1:1



CREATE TABLE customers (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(150) NOT NULL,
    phone          VARCHAR(20),
    auth_id        INT NOT NULL,
    date_created   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modified  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT tunmerce_customers_auth UNIQUE (auth_id), -- Ensuring the 1:1 relationship between the customers and auth schemas
    CONSTRAINT tunmerce_fk_customers_auth FOREIGN KEY (auth_id)
        REFERENCES auth(id)
        ON DELETE RESTRICT -- In order to prevent orphan records, we ensure no auth record can be deleted as all customers are expected to have an auth record
);



-- Staff Records: We create the staff schema and enforce the same unique and foreign key constraints to ensure they also have a 1:1 relationship with the auth schema

CREATE TABLE staff (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(150) NOT NULL,
    auth_id        INT NOT NULL,
    role           ENUM('admin', 'inventory_manager', 'customer_support') NOT NULL,
    date_created   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modified  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT tunmerce_staff_auth UNIQUE (auth_id),
    CONSTRAINT tunmerce_fk_staff_auth FOREIGN KEY (auth_id)
        REFERENCES auth(id)
        ON DELETE RESTRICT
);


-- Customer Addresses: By design, a customer can hold multiple addresses, this makes the relationship N:1


CREATE TABLE addresses (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    customer_id    INT NOT NULL,
    block_number   VARCHAR(20),
    street         VARCHAR(255) NOT NULL,
    city           VARCHAR(100) NOT NULL,
    state          VARCHAR(100) NOT NULL,
    country        VARCHAR(100) NOT NULL DEFAULT 'Nigeria',
    is_default     BOOLEAN NOT NULL DEFAULT FALSE,
    date_created   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modified  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT tunmerce_fk_addresses_customer FOREIGN KEY (customer_id)
        REFERENCES customers(id)
        ON DELETE CASCADE -- This constraint ensures that when a customer is deleted, all their addresses are also removed to avoid inconsitent lingering records.
);



-- Products: Each of our products belongs to one category, so that is a N:1 relationship since multiple products can reference a category.
CREATE TABLE products (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(255) NOT NULL,
    category_id    INT NOT NULL,
    description    TEXT,
    brand          VARCHAR(100),
    attributes     JSON,
    price          DECIMAL(12,2) NOT NULL,
    added_by       INT,
    date_created   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modified  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT tunmerce_chk_products_price CHECK (price > 0), -- we want to ensure that a product has a positive price
    CONSTRAINT tunmerce_fk_products_category FOREIGN KEY (category_id)
        REFERENCES product_categories(id)
        ON DELETE RESTRICT, 									-- We want to ensure that a category cannot be deleted when a product still references its
    CONSTRAINT tunmerce_fk_products_added_by FOREIGN KEY (added_by)
        REFERENCES staff(id)
        ON DELETE SET NULL -- if the staff that created the product ever gets deleted, we quickly set the reference to null to avoid reference error
);


-- Product images - Because a product could have many representing images, we have to create a schema to hold the images and reference the product. This is a N:1 relationship

CREATE TABLE product_images (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    product_id          INT NOT NULL,
    image_source        VARCHAR(500) NOT NULL,
    is_product_graphic  BOOLEAN NOT NULL DEFAULT FALSE,
    date_created        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modified       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT tunmerce_fk_images_product FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE
);














