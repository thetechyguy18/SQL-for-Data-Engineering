-- If you want to know how many actual departments exist in the company (without counting the same department multiple times for every employee):

-- SQL
SELECT COUNT(DISTINCT department) AS total_unique_departments 
FROM employees;

-- Example B: Count unique employee identities
-- If your table contains duplicate entries for the same person and you want to know the true number of individual employees:

-- SQL
SELECT COUNT(DISTINCT email) AS unique_employee_count 
FROM employees;