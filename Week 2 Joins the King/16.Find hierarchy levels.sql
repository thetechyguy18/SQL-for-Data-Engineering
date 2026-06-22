WITH RECURSIVE OrgHierarchy AS (
    -- 1. BASE ANCHOR: Start with the top boss (who has no manager)
    SELECT 
        employee_id, 
        first_name, 
        last_name, 
        job_title, 
        manager_id,
        1 AS tier_level  -- The top boss is Level 1
    FROM employee_hierarchy
    WHERE manager_id IS NULL
    
    UNION ALL
    
    -- 2. RECURSIVE STEP: Join the table back to the anchor to find direct reports
    SELECT 
        e.employee_id, 
        e.first_name, 
        e.last_name, 
        e.job_title, 
        e.manager_id,
        h.tier_level + 1 AS tier_level  -- Increment the tier level by 1 for each step down
    FROM employee_hierarchy e
    INNER JOIN OrgHierarchy h ON e.manager_id = h.employee_id
)
-- 3. FINAL SELECT: Pull everything out sorted cleanly by level
SELECT 
    tier_level,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    job_title
FROM OrgHierarchy
ORDER BY tier_level, employee_name;