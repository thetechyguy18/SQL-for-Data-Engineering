-- Here are 2 practical business questions that can be solved using a `CASE` statement on our dataset:

-- ### Question 1: Performance Bonus Allocation

-- > **The Challenge:** Write a query to display each employee's name, department ID, and a calculated "Holiday Bonus" amount. If an employee belongs to Department 1 (HR), their bonus is 10% of their salary. If they belong to Department 2 (IT), their bonus is 15%. For all other departments (including unassigned employees), the bonus is a flat 5%.-- Create the retail_customers table
CREATE TABLE retail_customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(255)
);

-- Insert sample records
INSERT INTO retail_customers (customer_id, customer_name, email) VALUES
(1, 'Alice Smith', 'alice.smith@gmail.com'),
(2, 'Bob Jones', 'bob.j@email.com'),
(3, 'Charlie Brown', 'charlie@yahoo.com'),
(4, 'Diana Prince', 'diana.p@email.com'),
(5, 'Evan Wright', 'evan.w@outlook.com'),
(6, 'Fiona Gallagher', 'fiona@email.com'),
(7, 'George Clark', 'george@hotmail.com');



-- ### Question 2: Market Segmentation Summary

-- > **The Challenge:** Write a query using conditional aggregation to find out how many customers in our `retail_customers` table use a corporate email address (`@email.com` vs. any other domain like `@gmail.com` or `@yahoo.com`). The final output should show two columns side-by-side: `Standard_Email_Count` and `Corporate_Email_Count`.


-- 1. The Two Types of CASE Syntax
-- There are two distinct ways to write a CASE statement depending on what you are testing.

-- Type A: The Simple CASE
-- Use this when you are comparing a single column against specific, exact values.

-- CASE column_name
--     WHEN value1 THEN result1
--     WHEN value2 THEN result2
--     ELSE default_result
-- END

-- Type B: The Searched CASE (Most Common)
-- Use this when you need complex evaluations, such as ranges (>, <, <=), logical operators (AND, OR), or comparing multiple different columns.

SELECT 
    first_name, 
    last_name, 
    salary,
    CASE 
        WHEN salary >= 100000 THEN 'Executive Tier'
        WHEN salary >= 75000 AND salary < 100000 THEN 'Mid-Senior Tier'
        ELSE 'Associate Tier'
    END AS salary_bracket
FROM employees;



SELECT 
    first_name, 
    last_name,
    CASE department_id
        WHEN 1 THEN 'Human Resources'
        WHEN 2 THEN 'Tech Support'
        WHEN 3 THEN 'Marketing Division'
        ELSE 'Other / Unassigned'
    END AS department_clean
FROM employees;


SELECT 
    COUNT(*) AS total_employees,
    COUNT(CASE WHEN salary >= 100000 THEN 1 END) AS high_earners,
    COUNT(CASE WHEN salary < 100000 THEN 1 END) AS standard_earners
FROM employees;


-- 💡 Crucial Rules to Remember
-- First Match Wins: The CASE statement evaluates sequentially from top to bottom. As soon as a condition evaluates to TRUE, it returns the result and stops looking at the rest.

-- The Importance of ELSE: If no conditions match and you didn't provide an ELSE clause, the statement will return NULL. Always include an ELSE as a safety net!

-- Data Type Matching: Every single THEN and ELSE result must return the same data type. You cannot return a string ('High') in the first row and a number (100) in the second row.