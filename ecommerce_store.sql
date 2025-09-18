-- ==============================
-- 📝 Assignment: Database Design and Normalization
-- Question 1: Build a Complete Database Management System
-- Use case: E-commerce Store
-- Single SQL file with CREATE DATABASE, CREATE TABLE and relationship constraints
-- ==============================

-- Create the database for the assignment
CREATE DATABASE IF NOT EXISTS ecommerce_store
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE ecommerce_store;

-- ==============================
-- Table: customers
-- Stores customer information. One-to-many: one customer -> many orders
-- ==============================
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(25),
    street_address VARCHAR(255),
    city VARCHAR(100),
    country VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==============================
-- Table: product_lines
-- Categories or product lines (e.g., "Laptops", "Accessories")
-- ==============================
CREATE TABLE product_lines (
    product_line_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- ==============================
-- Table: products
-- Products belong to a product_line (one-to-many)
-- ==============================
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_code VARCHAR(50) NOT NULL UNIQUE, -- SKU/identifier
    product_name VARCHAR(150) NOT NULL,
    product_line_id INT, -- FK to product_lines
    product_vendor VARCHAR(100),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_line_id) REFERENCES product_lines(product_line_id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- ==============================
-- Table: orders
-- Stores orders; one customer can have many orders (one-to-many)
-- ==============================
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    shipped_date DATETIME NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    shipping_address VARCHAR(255),
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (total_amount >= 0),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ==============================
-- Table: order_items
-- Many-to-many bridge between orders and products.
-- Composite primary key (order_id, product_id) ensures each product appears once per order.
-- Stores unit_price so the order history retains correct price even if product price changes.
-- ==============================
CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    -- composite primary key to uniquely identify product lines in an order
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ==============================
-- Table: payments (optional)
-- One-to-one-ish with orders in many systems (an order may have one or more payments)
-- ==============================
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(50),
    transaction_ref VARCHAR(150),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ==============================
-- Useful Indexes (non-unique) to speed common queries
-- ==============================
CREATE INDEX idx_products_line ON products(product_line_id);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_status ON orders(status);

-- ==============================
-- Sample data (small set) - optional but useful for testing
-- ==============================
INSERT INTO product_lines (name, description) VALUES
('Laptops', 'Portable computers and notebooks'),
('Accessories', 'Computer accessories like mouse, keyboard, bags');

INSERT INTO products (product_code, product_name, product_line_id, product_vendor, unit_price, stock_quantity)
VALUES
('LP-1001', 'Ultrabook Pro 14"', 1, 'AcmeTech', 1299.00, 10),
('LP-1002', 'Gaming Laptop 17"', 1, 'GamerCorp', 1899.00, 5),
('AC-2001', 'Wireless Mouse', 2, 'PeriphCo', 29.99, 150),
('AC-2002', 'Mechanical Keyboard', 2, 'PeriphCo', 89.99, 80);

INSERT INTO customers (first_name, last_name, email, phone, street_address, city, country)
VALUES
('John', 'Doe', 'john.doe@example.com','+234800000000','12 Market St','Lagos','Nigeria'),
('Jane', 'Smith', 'jane.smith@example.com','+234800000001','34 Commerce Ave','Abuja','Nigeria');

-- Create an order and order items
INSERT INTO orders (customer_id, shipping_address, total_amount, status)
VALUES (1, '12 Market St, Lagos, Nigeria', 1428.99, 'Processing');

-- Use LAST_INSERT_ID() to link items to the created order in scripts; here we assume order_id = 1
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES
(LAST_INSERT_ID(), 1, 1, 1299.00), -- Ultrabook Pro 14"
(LAST_INSERT_ID(), 3, 1, 29.99);   -- Wireless Mouse

-- Update the order total to reflect items (example: for environments that don't compute automatically)
UPDATE orders o
SET o.total_amount = (
    SELECT SUM(oi.quantity * oi.unit_price) FROM order_items oi WHERE oi.order_id = o.order_id
)
WHERE o.order_id = LAST_INSERT_ID();

-- ==============================
-- End of script
-- ==============================
