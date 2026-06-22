-- The Goal: List every single department owned by the company, 
-- showing the names of employees working inside them.


SELECT d.department_name, d.location, e.first_name, e.last_name
FROM employees e
RIGHT JOIN departments d 
    ON e.department_id = d.department_id
ORDER BY d.department_name;