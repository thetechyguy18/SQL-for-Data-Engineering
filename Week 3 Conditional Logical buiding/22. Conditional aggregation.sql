-- **Conditional Aggregation** is an advanced SQL technique where you combine a `CASE` statement inside an aggregate function (like `SUM()`, `COUNT()`, `AVG()`, or `MAX()`).

-- Instead of aggregating *all* rows in a column, it tells the database: **"Only perform this calculation on rows that meet a specific condition."**

-- This is the exact mechanism data analysts use to **pivot data** (turning rows into columns) and build dashboard summaries.

---

-- ## 1. How It Works (The Core Pattern)

-- Instead of running multiple separate queries with different `WHERE` clauses, you run a single query that filters the data on the fly inside the aggregation layer:



-- Let's use our `employees` table to solve real-world reporting problems in a single scan.

-- ### Example A: Transforming Rows into Columns (Pivoting)

-- Imagine executive leadership wants a breakdown of the total salary spending for just HR (Dept 1) and IT (Dept 2), displayed side-by-side as a summary card rather than a long list.

-- ```sql
SELECT 
    SUM(CASE WHEN department_id = 1 THEN salary ELSE 0 END) AS total_hr_spending,
    SUM(CASE WHEN department_id = 2 THEN salary ELSE 0 END) AS total_it_spending,
    AVG(CASE WHEN department_id = 2 THEN salary ELSE NULL END) AS avg_it_salary
FROM employees;



-- ### Example B: Grouped Conditional Auditing

-- You can combine conditional aggregation with a standard `GROUP BY` clause. Let's see how many "High Earners" (Salary > $100k) vs. "Standard Earners" exist *within each department*:

-- ```sql
SELECT 
    department_id,
    COUNT(*) AS total_staff,
    COUNT(CASE WHEN salary >= 100000 THEN 1 END) AS high_earners_count,
    COUNT(CASE WHEN salary < 100000 THEN 1 END) AS standard_earners_count
FROM employees
GROUP BY department_id;

```

-- ---

-- ## 💡 Why is this better than using a `WHERE` clause?

-- If you use a traditional `WHERE` clause, you permanently filter out rows from the entire query.

-- For instance, if you write `WHERE salary >= 100000`, your query can no longer tell you the total employee count or calculate the average of lower salaries because those rows were eliminated at the start.

-- **Conditional aggregation allows you to keep all data accessible while generating hyper-targeted metrics simultaneously.**

-- ---

-- ### ⚠️ Pro-Tip: `COUNT` vs. `SUM` Behavior

-- * **When using `COUNT`:** `COUNT` registers anything that isn't `NULL`. In `COUNT(CASE WHEN salary > 50000 THEN 1 END)`, if the condition fails, the `CASE` defaults to `NULL`, so `COUNT` skips it.
-- -- * **When using `SUM`:** Always provide an `ELSE 0`. If you write `SUM(CASE WHEN dept = 1 THEN salary END)` without an `ELSE`, a failing condition yields `NULL`. Adding `NULL` to a sum can cause the entire total to break.