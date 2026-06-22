-- INTERSECT (Finds Only the Overlap)
-- Returns only the records that exist in both tables.

-- SQL
SELECT first_name, last_name, email FROM retail_customers
INTERSECT
SELECT first_name, last_name, email FROM corporate_customers;
-- Result: 2 rows. Only Bob and Charlie are returned because they belong to both customer categories.

-- Note: If using MySQL (which historically lacked INTERSECT support), this can be emulated using an INNER JOIN.