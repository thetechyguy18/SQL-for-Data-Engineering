WITH RankedSalaries AS (
    SELECT 
        department, 
        first_name, 
        last_name, 
        salary,
        DENSE_RANK() OVER (
            PARTITION BY department 
            ORDER BY salary DESC
        ) AS salary_rank
    FROM employees
)
SELECT 
    department, 
    first_name, 
    last_name, 
    salary, 
    salary_rank
FROM RankedSalaries
WHERE salary_rank <= 3
ORDER BY department, salary_rank;