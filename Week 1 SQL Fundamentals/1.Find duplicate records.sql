
-- Code to find the number of duplicates 
SELECT first_name, last_name, email, COUNT(*) as occurrence_count
FROM employees
GROUP BY first_name, last_name, email
HAVING COUNT(*) > 1;