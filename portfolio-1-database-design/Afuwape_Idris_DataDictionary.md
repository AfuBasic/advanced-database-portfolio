# Data Dictionary
- customers: id, name, phone, auth_id, date_created,date_modified
addresses: id, block_number, street, city, state, country, customer_id, is_default, date_created,date_modified
- products - id, name, category_id, description, brand, attributes(JSONB column), price, added_by, date_created, date_modified
- favorite_products - id, product_id, customer_id, date_created, date_modified
- product_images - id, product_id, image_source, is_product_graphic, date_created, date_modified
- product_categories - id, category_name, date_created, date_modified
- cart_items - id, customer_id, product_id, quantity, date_created, date_modified
- stock - id, product_id, available_quantity, last_stock_qty, stocked_by, date_created, date_modified
- staff - id, name, auth_id, role, date_created, date_modified
- auth - id, email, password(hashed), user_type(customer, staff), date_created, date_modified
- orders - id, order_total, tax_amount, delivery_fee, order_status, customer_id, address_id, courier_name, tracking_number, delivered_at, date_created, date_modified
- payments - id, order_id, amount, method, status, reference, paid_at, date_created, date_modified
- order_items: id, order_id, product_id, quantity, unit_price

# Relationships

- Cart belongs to a customer
- Address belongs to a customer
- Order belongs to a customer
- cart contains products
- order contains products
- product belongs to at least a category
- stock blongs to a product
- Staff adds products
- staff stocks product
- order is delivered to an address
- order has payments
- customer favorites products
- customer has a login
- staff has login
