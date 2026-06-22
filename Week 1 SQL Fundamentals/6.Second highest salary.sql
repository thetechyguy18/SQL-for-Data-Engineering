-- Way 1 

SELECT salary 
FROM employees 
ORDER BY salary DESC 
LIMIT 1 OFFSET 1;

-- Way 2 
SELECT MAX(salary) AS second_highest_salary 
FROM employees 
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Way 3
WITH SalaryRanking AS (
    SELECT employee_id, first_name, last_name, salary, department,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
    FROM employees
)
SELECT * FROM SalaryRanking 
WHERE salary_rank = 2;