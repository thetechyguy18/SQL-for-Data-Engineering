-- Gives you a coommon records between both the tables

SELECT e.first_name, e.last_name, d.department_name, d.location
FROM employees e
INNER JOIN departments d 
    ON e.department_id = d.department_id
ORDER BY d.department_name;