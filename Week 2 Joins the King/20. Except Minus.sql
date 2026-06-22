EXCEPT / MINUS (Subtracts One Group from Another)
Returns records from the first query that do not exist in the second query.

💡 Syntax Note: Oracle and older systems use the keyword MINUS. SQL Server, PostgreSQL, and modern engines use EXCEPT.

SQL
-- "Show me customers who are ONLY retail buyers, not corporate buyers"
SELECT first_name, last_name, email FROM retail_customers
EXCEPT
SELECT first_name, last_name, email FROM corporate_customers;