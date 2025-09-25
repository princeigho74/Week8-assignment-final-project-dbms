🛒 E-commerce Store Database (SQL Project)
📌 Overview

This project implements a relational database management system (RDBMS) for an E-commerce Store using MySQL.
It demonstrates database design, normalization, and relationship constraints, covering customers, products, orders, payments, and order management.

The script includes:

Database creation

Table definitions with constraints (PK, FK, CHECK, UNIQUE)

Relationship mappings (1-to-many, many-to-many)

Indexes for performance

Sample test data

🗂️ Database Schema
1. customers

Stores customer details.

One-to-many → A customer can place multiple orders.

Unique constraint on email.

2. product_lines

Defines product categories (e.g., Laptops, Accessories).

One-to-many → A product line can have many products.

3. products

Stores product details.

Linked to product_lines.

Constraints:

unit_price >= 0

stock_quantity >= 0

4. orders

Stores customer orders.

One-to-many → One customer can have many orders.

Tracks shipping details, order status, and total amount.

5. order_items

Bridge table between orders and products.

Many-to-many relationship.

Composite primary key (order_id, product_id) ensures unique product entry per order.

Stores unit_price at the time of purchase for accurate history.

6. payments

Tracks order payments.

One-to-many → An order may have multiple payments (e.g., partial payments).

🔑 Relationships Summary

Customer → Orders: 1-to-Many

Order → Order_Items → Products: Many-to-Many

Product_Line → Products: 1-to-Many

Order → Payments: 1-to-Many

⚡ Indexes

idx_products_line → Speeds lookups by product line.

idx_orders_customer → Optimizes queries by customer.

idx_orders_status → Improves filtering by order status.

🧪 Sample Data

The script inserts test data:

Product Lines: Laptops, Accessories

Products: Ultrabook Pro, Gaming Laptop, Wireless Mouse, Mechanical Keyboard

Customers: John Doe, Jane Smith

Orders: Example order with items and recalculated total

▶️ How to Run

Copy the SQL script into a file named ecommerce_store.sql.

Run in MySQL environment:

mysql -u root -p < ecommerce_store.sql


Verify with queries:

USE ecommerce_store;
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;

✅ Features Demonstrated

Proper normalization (no redundant data).

Referential integrity with foreign keys.

Check constraints for data quality.

Indexes for performance.

Example CRUD-ready schema for an E-commerce Store.

📚 Learning Outcomes

By studying this project, you will understand:

How to design and normalize a database.

How to implement relationships in SQL.

Best practices in database schema design.
