-- A. UNION (Combines + Removes Duplicates)
-- Combines the records of both queries and strips out any duplicates. If someone is in both tables, they show up exactly once.

-- SQL
SELECT first_name, last_name, email FROM retail_customers
UNION
SELECT first_name, last_name, email FROM corporate_customers;
Result: 10 rows. Bob and Charlie exist in both tables but are only listed once.

-- B. UNION ALL (Combines + Keeps Duplicates)
-- Combines the records of both queries blindly. It doesn't check for duplicates, making it much faster than a standard UNION.

-- SQL
SELECT first_name, last_name, email FROM retail_customers
UNION ALL
SELECT first_name, last_name, email FROM corporate_customers;