The `NTH_VALUE()` function is an SQL window function that allows you to retrieve a value from a specific, custom row position ($N\text{-th}$ row) within an ordered set of rows or partitions.

While `FIRST_VALUE()` gets row 1 and `LAST_VALUE()` gets the final row, `NTH_VALUE()` gives you the surgical precision to pull row 2, row 5, or any specific rank you want.

---

## 1. The Syntax Blueprint

```sql
NTH_VALUE(column_to_fetch, N) OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
    [Window Frame Clause]
)

```

* **`N`**: The exact position of the row you want to target (e.g., `2` for the second row). It must be a positive integer.

### ⚠️ The Golden Rule: You MUST Override the Window Frame

Just like `LAST_VALUE()`, `NTH_VALUE()` falls victim to SQL's default sliding window frame (`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`).

If you try to find the 3rd highest salary, but your query is currently processing row 2, the window hasn't even reached row 3 yet! The function will return `NULL`.

To fix this, you **must** tell the database to look at the entire partition from start to finish by adding `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`.

---

## 2. Practical Example: Finding the 2nd Highest Earner

Using our unified `employees` dataset, let's look inside each department, sort salaries from highest to lowest, and extract the exact salary of the **second-highest paid employee** to map as a benchmark next to everyone.

```sql
SELECT 
    department_id,
    first_name,
    salary,
    -- We target the 2nd row (N = 2) in our DESC sorted list
    NTH_VALUE(salary, 2) OVER (
        PARTITION BY department_id 
        ORDER BY salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS second_highest_dept_salary
FROM employees
WHERE department_id IS NOT NULL;

```

### The Output Matrix

| department_id | first_name | salary | second_highest_dept_salary | Analytical Value |
| --- | --- | --- | --- | --- |
| **1** | Arthur | $150,000.00 | **$95,000.00** | Successfully grabbed row 2 (Guinevere) |
| **1** | Guinevere | $95,000.00 | **$95,000.00** | Stays locked onto the 2nd position |
| **2** | Merlin | $110,000.00 | **$95,000.00** | Successfully grabbed row 2 (Lancelot) |
| **2** | Lancelot | $95,000.00 | **$95,000.00** | Stays locked onto the 2nd position |
| **2** | Gawain | $65,000.00 | **$95,000.00** | Stays locked onto the 2nd position |

---

## 3. Alternative: `NTH_VALUE()` vs `DENSE_RANK()`

What happens if you try to use `NTH_VALUE(salary, 2)` but your data has a tie for the top spot (e.g., two people making $150,000)?

* `NTH_VALUE()` will blindly grab row 2, which is just the second person making $150,000.
* If your goal is to find the **second distinct salary tier**, it is safer to use a `DENSE_RANK()` CTE instead:

```sql
-- Alternative approach when tracking strict distinct rank tiers with ties
WITH RankedSalaries AS (
    SELECT first_name, salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS dr
    FROM employees
)
SELECT first_name, salary 
FROM RankedSalaries 
WHERE dr = 2; -- Targets the 2nd distinct salary tier

```

---

## 💡 Engine Compatibility Note

While standard window functions like `ROW_NUMBER()` or `SUM()` work everywhere, `NTH_VALUE()` is supported natively in **PostgreSQL, Oracle, MySQL (8.0+), and Snowflake**, but it is **not supported in SQL Server (T-SQL)**. For SQL Server, you must use the `LEAD/LAG` or `DENSE_RANK` CTE patterns to achieve the same result!