-- For MySQL (MySQL doesn't support FULL OUTER JOIN natively, so we combine 
--LEFT and RIGHT joins)

SELECT e.first_name, e.last_name, d.department_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id
UNION
SELECT e.first_name, e.last_name, d.department_name
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id;

-- For PostgreSQL / SQL Server / Oracle:

SELECT e.first_name, e.last_name, d.department_name
FROM employees e
FULL OUTER JOIN departments d 
ON e.department_id = d.department_id;