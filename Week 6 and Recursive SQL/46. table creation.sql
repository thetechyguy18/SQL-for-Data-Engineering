-- Day 15 & 21: Employees and Sales Data
CREATE TABLE employees_data (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    department VARCHAR(50),
    salary DECIMAL(10,2),
    manager_id INT -- Used for Day 18
);

CREATE TABLE daily_sales (
    sales_date DATE PRIMARY KEY,
    amount DECIMAL(10,2)
);

-- Day 19: Category Hierarchy
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50),
    parent_category_id INT
);

-- Day 20: Graph/Flight Routes
CREATE TABLE flights (
    origin VARCHAR(50),
    destination VARCHAR(50),
    cost INT
);

-- INSERTING MOCK DATA
INSERT INTO employees_data VALUES 
(1, 'Alice Boss', 'Executive', 150000.00, NULL),
(2, 'Bob Manager', 'Sales', 90000.00, 1),
(3, 'Charlie Rep', 'Sales', 50000.00, 2),
(4, 'David Rep', 'Sales', 45000.00, 2),
(5, 'Eva Manager', 'HR', 85000.00, 1),
(6, 'Frank Specialist', 'HR', 48000.00, 5);

INSERT INTO daily_sales VALUES 
('2026-06-01', 100.00),
('2026-06-02', 150.00),
('2026-06-03', 200.00),
('2026-06-04', 50.00);

INSERT INTO categories VALUES 
(1, 'Electronics', NULL),
(2, 'Laptops', 1),
(3, 'Smartphones', 1),
(4, 'Gaming Laptops', 2),
(5, 'Accessories', NULL);

INSERT INTO flights VALUES 
('New York', 'London', 500),
('London', 'Paris', 100),
('Paris', 'Tokyo', 800),
('New York', 'Paris', 700);