SELECT employee_id, first_name, last_name, job_title
FROM employee_hierarchy
WHERE manager_id IS NULL;