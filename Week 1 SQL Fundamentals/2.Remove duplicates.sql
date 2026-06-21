-- Create the employees table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    department VARCHAR(50),
    salary DECIMAL(10, 2)
);

-- Insert 25 records (including intentional duplicates)
INSERT INTO employees (first_name, last_name, email, department, salary) VALUES
('John', 'Doe', 'john.doe@example.com', 'HR', 55000.00),
('Jane', 'Smith', 'jane.smith@example.com', 'Marketing', 62000.00),
('Michael', 'Brown', 'michael.brown@example.com', 'IT', 75000.00),
-- Duplicate 1 (John Doe)
('John', 'Doe', 'john.doe@example.com', 'HR', 55000.00), 
('Alice', 'Johnson', 'alice.j@example.com', 'Finance', 80000.00),
('Bob', 'Miller', 'bob.miller@example.com', 'IT', 72000.00),
-- Duplicate 2 (Jane Smith - different dept/salary, but same person info)
('Jane', 'Smith', 'jane.smith@example.com', 'Sales', 65000.00), 
('Charlie', 'Davis', 'charlie.d@example.com', 'Marketing', 58000.00),
('Diana', 'Garcia', 'diana.g@example.com', 'HR', 54000.00),
('Evan', 'Martinez', 'evan.m@example.com', 'IT', 90000.00),
-- Duplicate 3 (Michael Brown)
('Michael', 'Brown', 'michael.brown@example.com', 'IT', 75000.00), 
('Fiona', 'Clark', 'fiona.c@example.com', 'Finance', 83000.00),
('George', 'Rodriguez', 'george.r@example.com', 'Sales', 61000.00),
('Hannah', 'Lewis', 'hannah.l@example.com', 'Marketing', 59000.00),
('Ian', 'Walker', 'ian.w@example.com', 'IT', 68000.00),
-- Duplicate 4 (John Doe - a third entry)
('John', 'Doe', 'john.doe@example.com', 'Operations', 56000.00), 
('Julia', 'Hall', 'julia.h@example.com', 'HR', 57000.00),
('Kevin', 'Allen', 'kevin.a@example.com', 'Finance', 79000.00),
('Lisa', 'Young', 'lisa.y@example.com', 'Sales', 63000.00),
-- Duplicate 5 (Bob Miller)
('Bob', 'Miller', 'bob.miller@example.com', 'IT', 72000.00), 
('Matt', 'King', 'matt.k@example.com', 'Marketing', 60000.00),
('Nancy', 'Wright', 'nancy.w@example.com', 'HR', 55000.00),
('Oscar', 'Lopez', 'oscar.l@example.com', 'IT', 71000.00),
('Paul', 'Hill', 'paul.h@example.com', 'Finance', 82000.00),
('Ryan', 'Scott', 'ryan.scott@example.com', 'Sales', 64000.00);



WITH CTE_Duplicates AS (
    SELECT employee_id,
           ROW_NUMBER() OVER (
               PARTITION BY first_name, last_name, email 
               ORDER BY employee_id
           ) AS row_num
    FROM employees
)
DELETE FROM employees
WHERE employee_id IN (
    SELECT employee_id 
    FROM CTE_Duplicates 
    WHERE row_num > 1
);