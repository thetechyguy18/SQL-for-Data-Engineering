-- **Pivoting data** is the process of transforming data from a **rows-first format (long format)** into a **columns-first format (wide format)**.

-- It is used to turn raw, transactional logs into clean, summarized matrix reports or dashboards.

-- ---

-- ## 1. Visualizing the Concept

-- Imagine you have a sales or employee table structured like the left side of this diagram. Pivoting rotates those repeating row values into their own individual column headers:

-- ---

-- ## 2. How to Pivot in SQL

-- There are two primary ways to pivot data in SQL: the universal method using **Conditional Aggregation**, and the built-in **`PIVOT` operator** available in specific database engines.

-- ### Method A: The Universal Way (Conditional Aggregation)

-- This method works flawlessly across **all** relational databases (MySQL, PostgreSQL, SQL Server, Oracle). It uses a combination of `SUM()` or `COUNT()` alongside a `CASE` statement.

-- Let's say we want to see the total salary spending for departments 1, 2, and 3, broken down by job tiers horizontally:

-- ```sql
SELECT 
    department_id,
    SUM(CASE WHEN salary >= 100000 THEN salary ELSE 0 END) AS Executive_Spend,
    SUM(CASE WHEN salary >= 70000 AND salary < 100000 THEN salary ELSE 0 END) AS MidSenior_Spend,
    SUM(CASE WHEN salary < 70000 THEN salary ELSE 0 END) AS Associate_Spend
FROM employees
GROUP BY department_id;

```

-- ### Method B: Using the Native `PIVOT` Operator

-- If you are using **SQL Server, Oracle, or Snowflake**, there is a dedicated `PIVOT` operator designed specifically for this task.

-- ```sql
SELECT * FROM (
    -- 1. Source Data
    SELECT department_id, salary 
    FROM employees
) AS SourceTable
PIVOT (
    -- 2. The Aggregation and the values to rotate
    SUM(salary)
    FOR department_id IN ([1], [2], [3])
) AS PivotTable;

```

-- ---

-- ## 3. Long vs. Wide Format: When to Use Which?

-- | Feature | Long Format (Rows) | Wide Format (Pivoted Columns) |
-- | --- | --- | --- |
-- | **Primary Use** | Database storage, logging transactional data. | Business reporting, dashboards, and Excel exports. |
-- | **Scalability** | **Excellent.** Adding a new department just means adding new rows. | **Poor.** Adding a new department requires changing the SQL code to add a new column header. |
-- | **Readability** | Hard for humans to scan quickly. | Easy for humans to analyze at a single glance. |

-- ### 💡 The Golden Rule of Pivoting

-- To successfully pivot data, you must always determine three things beforehand:

-- 1. **The Row Group:** What column stays vertical? (e.g., `department_id`)
-- 2. **The Pivot Column:** What column's distinct values will become the new horizontal headers? (e.g., `salary_bracket` or dates)
-- 3. **The Value:** What numeric field are you calculating inside the matrix cells? (e.g., `SUM(salary)` or `COUNT(employee_id)`)