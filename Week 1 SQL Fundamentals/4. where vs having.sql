-- where filtering on rows 

SELECT first_name, salary 
FROM employees 
WHERE salary > 60000;


-- having works with Aggregation or filtering on Aggregation
SELECT department, COUNT(employee_id) AS total_staff
FROM employees
GROUP BY department
HAVING COUNT(employee_id) > 5;