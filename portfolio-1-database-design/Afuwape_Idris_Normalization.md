# Normalization Explanation
Normalization is the organization of data efficiently to improve relationships between schemas and reduce redundancy.

Let's use the order table as our case study. Imagine we stored all records of orders alongside the product, customer, delivery address.
We will end up with a gigantic inaccurate table on the long run, the records in that table will be inconsistent with each order made by the customer.

### The unormalized table
| Order ID | Customer Name | Customer Email   | Customer Phone | Delivery Addresses                                   | Products                     | Categories             | Unit Prices (₦)   | Quantities | Order Total (₦) |
|----------|---------------|------------------|----------------|------------------------------------------------------|------------------------------|------------------------|-------------------|------------|-----------------|
| 1001     | Ada Obi       | ada@mail.com     | 08031234567    | 12 Allen Ave, Ikeja, Lagos; 5 Wuse St, Abuja         | iPhone 15, Phone Case        | Mobile Devices, Mobile Accessories | 950000, 8000 | 1, 2 | 966000 |
| 1002     | Ada Obi       | ada@mail.com     | 08031234567    | 12 Allen Ave, Ikeja, Lagos; 5 Wuse St, Abuja         | Nike Air Max                 | Footwear               | 85000             | 1          | 85000           |
| 1003     | Tunde Bello   | tunde@mail.com   | 08129876543    | 3 Ring Rd, Ibadan, Oyo                               | PlayStation 5, iPhone 15     | Gaming Consoles, Mobile Devices | 650000, 950000 | 1, 1 | 1600000 |
| 1004     | Chika Eze     | chika@mail.com   | 07065554433    | 9 Aba Rd, Port Harcourt, Rivers                      | Lego City Set                | Children's Toys        | 35000             | 3          | 105000          |

The data above is unorganized, redundant and will be inconsistent on the long run. If any user updates their email on the long run, their old email sits in here. If we look at the product, iphone 15 appears in two places, 
if the name changes in the future to Iphone 15, the table keeps the old name and data becomes inconsistent. We also have records that are not needed but are being shown because we want to have every possible
information about the order, the category has no business being in the order table but product needs it, maybe in the future we know what categories to suggest more often to the user. If iphone 15 category changes to 
smartphone in the future, we run the risk of suggesting outdate information to the customer. 

So let's go through our first Normalization flow.

### 1NF
We ensure atomicity by eliminating duplicate columns.

**Table: Order_Lines (1NF)**, primary key = (Order ID, Product ID)

| Order ID | Product ID | Customer ID | Customer Name | Customer Email | Customer Phone | Delivery Street | Delivery City | Delivery State | Product Name  | Category           | Unit Price (₦) | Quantity | Order Total (₦) |
|----------|------------|-------------|---------------|----------------|----------------|-----------------|---------------|----------------|---------------|--------------------|----------------|----------|-----------------|
| 1001     | P01        | C01         | Ada Obi       | ada@mail.com   | 08031234567    | 12 Allen Ave    | Ikeja         | Lagos          | iPhone 15     | Mobile Devices     | 950000         | 1        | 966000          |
| 1001     | P02        | C01         | Ada Obi       | ada@mail.com   | 08031234567    | 12 Allen Ave    | Ikeja         | Lagos          | Phone Case    | Mobile Accessories | 8000           | 2        | 966000          |
| 1002     | P03        | C01         | Ada Obi       | ada@mail.com   | 08031234567    | 5 Wuse St       | Abuja         | FCT            | Nike Air Max  | Footwear           | 85000          | 1        | 85000           |
| 1003     | P04        | C02         | Tunde Bello   | tunde@mail.com | 08129876543    | 3 Ring Rd       | Ibadan        | Oyo            | PlayStation 5 | Gaming Consoles    | 650000         | 1        | 1600000         |
| 1003     | P01        | C02         | Tunde Bello   | tunde@mail.com | 08129876543    | 3 Ring Rd       | Ibadan        | Oyo            | iPhone 15     | Mobile Devices     | 950000         | 1        | 1600000         |
| 1004     | P05        | C03         | Chika Eze     | chika@mail.com | 07065554433    | 9 Aba Rd        | Port Harcourt | Rivers         | Lego City Set | Children's Toys    | 35000          | 3        | 105000          |

**Table: Customer_Addresses (1NF)**, primary key = Address ID

| Address ID | Customer ID | Street       | City          | State  |
|------------|-------------|--------------|---------------|--------|
| A01        | C01         | 12 Allen Ave | Ikeja         | Lagos  |
| A02        | C01         | 5 Wuse St    | Abuja         | FCT    |
| A03        | C02         | 3 Ring Rd    | Ibadan        | Oyo    |
| A04        | C03         | 9 Aba Rd     | Port Harcourt | Rivers |



### 2NF
We ensure that every non-key attributes are fully dependent on their primary key.

**Table: Orders (2NF)**, primary key = Order ID

| Order ID | Customer ID | Customer Name | Customer Email | Customer Phone | Delivery Street | Delivery City | Delivery State | Order Total (₦) |
|----------|-------------|---------------|----------------|----------------|-----------------|---------------|----------------|-----------------|
| 1001     | C01         | Ada Obi       | ada@mail.com   | 08031234567    | 12 Allen Ave    | Ikeja         | Lagos          | 966000          |
| 1002     | C01         | Ada Obi       | ada@mail.com   | 08031234567    | 5 Wuse St       | Abuja         | FCT            | 85000           |
| 1003     | C02         | Tunde Bello   | tunde@mail.com | 08129876543    | 3 Ring Rd       | Ibadan        | Oyo            | 1600000         |
| 1004     | C03         | Chika Eze     | chika@mail.com | 07065554433    | 9 Aba Rd        | Port Harcourt | Rivers         | 105000          |

**Table: Products (2NF)**, primary key = Product ID

| Product ID | Product Name  | Category           | Current Price (₦) |
|------------|---------------|--------------------|-------------------|
| P01        | iPhone 15     | Mobile Devices     | 950000            |
| P02        | Phone Case    | Mobile Accessories | 8000              |
| P03        | Nike Air Max  | Footwear           | 85000             |
| P04        | PlayStation 5 | Gaming Consoles    | 650000            |
| P05        | Lego City Set | Children's Toys    | 35000             |

**Table: Order_Items (2NF)**, primary key = (Order ID, Product ID)

| Order ID | Product ID | Quantity | Unit Price Paid (₦) |
|----------|------------|----------|---------------------|
| 1001     | P01        | 1        | 950000              |
| 1001     | P02        | 2        | 8000                |
| 1002     | P03        | 1        | 85000               |
| 1003     | P04        | 1        | 650000              |
| 1003     | P01        | 1        | 950000              |
| 1004     | P05        | 3        | 35000               |

**Table: Customer_Addresses** (unchanged from 1NF)


Note: The reason price appears twice is price of product is subject to change but we do not want that reflecting on the order. Since the price paid at the point of order doesn't change.


### 3NF
We remove transitive dependencies

**Table: Customers (3NF)**, primary key = Customer ID

| Customer ID | Customer Name | Customer Email | Customer Phone |
|-------------|---------------|----------------|----------------|
| C01         | Ada Obi       | ada@mail.com   | 08031234567    |
| C02         | Tunde Bello   | tunde@mail.com | 08129876543    |
| C03         | Chika Eze     | chika@mail.com | 07065554433    |

**Table: Addresses (3NF)**, primary key = Address ID, foreign key = Customer ID

| Address ID | Customer ID | Street       | City          | State  |
|------------|-------------|--------------|---------------|--------|
| A01        | C01         | 12 Allen Ave | Ikeja         | Lagos  |
| A02        | C01         | 5 Wuse St    | Abuja         | FCT    |
| A03        | C02         | 3 Ring Rd    | Ibadan        | Oyo    |
| A04        | C03         | 9 Aba Rd     | Port Harcourt | Rivers |

**Table: Orders (3NF)**, primary key = Order ID, foreign keys = Customer ID, Address ID

| Order ID | Customer ID | Address ID | Order Total (₦) |
|----------|-------------|------------|-----------------|
| 1001     | C01         | A01        | 966000          |
| 1002     | C01         | A02        | 85000           |
| 1003     | C02         | A03        | 1600000         |
| 1004     | C03         | A04        | 105000          |

**Table: Categories (3NF)**, primary key = Category ID

| Category ID | Category Name      | Description                        |
|-------------|--------------------|------------------------------------|
| CT01        | Mobile Devices     | Phones and tablets                 |
| CT02        | Mobile Accessories | Cases, chargers, earphones         |
| CT03        | Footwear           | Shoes, sneakers and sandals        |
| CT04        | Gaming Consoles    | Consoles and gaming accessories    |
| CT05        | Children's Toys    | Toys and games for children        |

**Table: Products (3NF)**, primary key = Product ID, foreign key = Category ID

| Product ID | Product Name  | Category ID | Current Price (₦) |
|------------|---------------|-------------|-------------------|
| P01        | iPhone 15     | CT01        | 950000            |
| P02        | Phone Case    | CT02        | 8000              |
| P03        | Nike Air Max  | CT03        | 85000             |
| P04        | PlayStation 5 | CT04        | 650000            |
| P05        | Lego City Set | CT05        | 35000             |

**Table: Order_Items** (unchanged from 2NF)


