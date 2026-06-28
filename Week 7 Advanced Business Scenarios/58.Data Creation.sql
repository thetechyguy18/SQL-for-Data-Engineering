-- Drop tables if they exist to ensure a clean slate
IF OBJECT_ID('dbo.orders', 'U') IS NOT NULL DROP TABLE dbo.orders;
IF OBJECT_ID('dbo.products', 'U') IS NOT NULL DROP TABLE dbo.products;
IF OBJECT_ID('dbo.user_activity', 'U') IS NOT NULL DROP TABLE dbo.user_activity;
IF OBJECT_ID('dbo.user_signups', 'U') IS NOT NULL DROP TABLE dbo.user_signups;

-- 1. Tables for Customer Metrics (Retention, Cohort, MAU, Churn, CLV)
CREATE TABLE user_signups (
    user_id INT PRIMARY KEY,
    signup_date DATE
);

CREATE TABLE user_activity (
    activity_id INT PRIMARY KEY,
    user_id INT,
    activity_date DATE
);

-- 2. Tables for Revenue & Product Metrics (Growth, Rolling Sales, Rankings)
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    user_id INT,
    product_id INT,
    order_date DATE,
    order_amount DECIMAL(10,2)
);

-- INSERT SAMPLE DATA
-- Signups across Jan, Feb, and Mar 2026
INSERT INTO user_signups VALUES 
(101, '2026-01-15'), 
(102, '2026-01-20'), 
(103, '2026-02-10'), 
(104, '2026-02-18'),
(105, '2026-03-05');

-- Activity records mapping user lifecycles
INSERT INTO user_activity VALUES 
(1, 101, '2026-01-15'), (2, 101, '2026-02-15'), (3, 101, '2026-03-10'),
(4, 102, '2026-01-20'), (5, 102, '2026-03-22'),
(6, 103, '2026-02-10'), (7, 103, '2026-02-25'),
(8, 104, '2026-02-18'); -- Note: User 104 breaks activity here (Churns in March)

-- Product Catalog
INSERT INTO products VALUES 
(1, 'Wireless Mouse', 'Accessories'),
(2, 'Mechanical Keyboard', 'Accessories'),
(3, '4K Monitor', 'Electronics');

-- Order ledger across Jan, Feb, and March 2026
INSERT INTO orders VALUES 
(1001, 101, 1, '2026-01-20', 50.00),
(1002, 102, 2, '2026-02-05', 150.00),
(1003, 101, 3, '2026-03-01', 600.00),
(1004, 103, 1, '2026-03-02', 50.00),
(1005, 104, 2, '2026-03-03', 150.00),
(1006, 105, 1, '2026-03-04', 50.00),
(1007, 101, 2, '2026-03-05', 150.00),
(1008, 102, 3, '2026-03-06', 600.00);