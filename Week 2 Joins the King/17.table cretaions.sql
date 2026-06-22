-- 1. Create Retail Customers Table
CREATE TABLE retail_customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100)
);

-- 2. Create Corporate Customers Table
CREATE TABLE corporate_customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100)
);

-- 3. Insert 6 Retail Customers
INSERT INTO retail_customers (first_name, last_name, email) VALUES
('Alice', 'Smith', 'alice.smith@email.com'),     -- Only Retail
('Bob', 'Jones', 'bob.jones@email.com'),         -- Both Retail & Corporate
('Charlie', 'Brown', 'charlie.b@email.com'),     -- Both Retail & Corporate
('Diana', 'Prince', 'diana.p@email.com'),       -- Only Retail
('Evan', 'Wright', 'evan.w@email.com'),         -- Only Retail
('Fiona', 'Gallagher', 'fiona.g@email.com');    -- Only Retail

-- 4. Insert 6 Corporate Customers
INSERT INTO corporate_customers (first_name, last_name, email) VALUES
('Bob', 'Jones', 'bob.jones@email.com'),         -- Both Retail & Corporate
('Charlie', 'Brown', 'charlie.b@email.com'),     -- Both Retail & Corporate
('George', 'Clark', 'george.c@email.com'),       -- Only Corporate
('Hannah', 'Lewis', 'hannah.l@email.com'),       -- Only Corporate
('Ian', 'Malcolm', 'ian.m@email.com'),           -- Only Corporate
('Julia', 'Roberts', 'julia.r@email.com');       -- Only Corporate