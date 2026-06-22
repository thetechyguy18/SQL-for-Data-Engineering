SELECT DISTINCT salary 
FROM employees e1
WHERE 2 = (
    SELECT COUNT(DISTINCT salary) 
    FROM employees e2 
    WHERE e2.salary > e1.salary
);


-- To find the 5th highest salary (Offset = 4)
SELECT DISTINCT salary 
FROM employees 
ORDER BY salary DESC 
LIMIT 1 OFFSET 4;


WITH RankedSalaries AS (
    SELECT employee_id, first_name, last_name, salary, department,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS ranking
    FROM employees
)
SELECT * FROM RankedSalaries 
WHERE ranking = 5; -- Change '5' to whatever N you want