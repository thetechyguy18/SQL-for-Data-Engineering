
-- The Goal: List every single employee in the company, showing their 
--department info if they have one, or leaving it blank if they don't.

SELECT e.first_name, e.last_name, d.department_name, d.location
FROM employees e
LEFT JOIN departments d 
    ON e.department_id = d.department_id;