-- 1. Create the DEPARTMENTS Table
CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(50) NOT NULL,
    location VARCHAR(50)
);

-- 2. Create the EMPLOYEES Table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2),
    department_id INT
);

-- 3. Insert 20 Records into DEPARTMENTS
INSERT INTO departments (department_name, location) VALUES
('HR', 'New York'),
('IT Support', 'San Francisco'),
('Marketing', 'Chicago'),
('Finance', 'London'),
('Legal', 'New York'),
('Operations', 'Atlanta'),
('Sales', 'Miami'),
('R&D', 'Boston'),
('Customer Success', 'Austin'),
('Data Analytics', 'San Francisco'),
('Product Management', 'Seattle'),
('Design', 'Austin'),
('Quality Assurance', 'Boston'),
('Security', 'Washington DC'),
('Facilities', 'Chicago'),
('Procurement', 'Atlanta'),
('Public Relations', 'London'),
('Training', 'Miami'),
('Strategy', 'Seattle'),
('Logistics', 'Houston'); -- Last few departments have no employees assigned yet

-- 4. Insert 25 Records into EMPLOYEES
INSERT INTO employees (first_name, last_name, salary, department_id) VALUES
('Alice', 'Johnson', 85000.00, 1),     -- HR
('Bob', 'Miller', 90000.00, 2),        -- IT Support
('Charlie', 'Davis', 60000.00, 2),     -- IT Support
('Diana', 'Garcia', 75000.00, 3),      -- Marketing
('Evan', 'Martinez', 95000.00, NULL),   -- No Department (Contractor)
('Fiona', 'Clark', 72000.00, NULL),     -- No Department (Onboarding)
('George', 'Rodriguez', 110000.00, 5),  -- Legal
('Hannah', 'Lewis', 68000.00, 6),       -- Operations
('Ian', 'Walker', 82000.00, 7),         -- Sales
('Julia', 'Hall', 125000.00, 8),        -- R&D
('Kevin', 'Allen', 63000.00, 9),        -- Customer Success
('Lisa', 'Young', 98000.00, 10),        -- Data Analytics
('Matt', 'King', 105000.00, 11),       -- Product Management
('Nancy', 'Wright', 77000.00, 12),      -- Design
('Oscar', 'Lopez', 71000.00, 13),       -- Quality Assurance
('Paul', 'Hill', 89000.00, 14),        -- Security
('Ryan', 'Scott', 54000.00, 15),        -- Facilities
('Sarah', 'Green', 62000.00, 16),       -- Procurement
('Thomas', 'Baker', 81000.00, 1),       -- HR
('Ursula', 'Adams', 93000.00, 2),       -- IT Support
('Victor', 'Nelson', 130000.00, 8),     -- R&D
('Wendy', 'Hill', 74000.00, 7),         -- Sales
('Xavier', 'Cruz', 102000.00, 10),      -- Data Analytics
('Yolanda', 'Gomez', 88000.00, NULL),   -- No Department
('Zachary', 'Grey', 67000.00, NULL);    -- No Department