WITH DeptAvgSalary AS (
    -- CTE 1: Get average department salaries
    SELECT department, AVG(salary) AS avg_sal
    FROM employees_data
    GROUP BY department
)
SELECT * FROM DeptAvgSalary;