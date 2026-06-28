WITH DeptAvgSalary AS (
    -- CTE 1: Get average department salaries
    SELECT department, AVG(salary) AS avg_sal
    FROM employees_data
    GROUP BY department
),
HighEarners AS (
    -- CTE 2: Filter employees making more than their department avg
    SELECT e.emp_name, e.department, e.salary, d.avg_sal
    FROM employees_data e
    JOIN DeptAvgSalary d ON e.department = d.department
    WHERE e.salary >= d.avg_sal
)
SELECT * FROM HighEarners;