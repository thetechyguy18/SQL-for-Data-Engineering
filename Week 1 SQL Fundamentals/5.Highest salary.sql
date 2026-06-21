SELECT MAX(salary) AS highest_salary 
FROM employees;


SELECT * 
FROM employees 
WHERE salary = (SELECT MAX(salary) FROM employees);