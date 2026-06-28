-- Day 18: Employee Hierarchy (Organization Tree)
-- Goal: Track management depth/levels from top executives downward.

-- SQL
-- WITH OrgHierarchy AS (
--     -- Anchor: Find the CEO / Top level boss
--     SELECT emp_id, emp_name, manager_id, 1 AS OrgLevel
--     FROM employees_data
--     WHERE manager_id IS NULL
    
--     UNION ALL
    
--     -- Recursive Step: Join remaining employees to their managers
--     SELECT e.emp_id, e.emp_name, e.manager_id, o.OrgLevel + 1
--     FROM employees_data e
--     JOIN OrgHierarchy o ON e.manager_id = o.emp_id
-- )
-- SELECT * FROM OrgHierarchy ORDER BY OrgLevel;