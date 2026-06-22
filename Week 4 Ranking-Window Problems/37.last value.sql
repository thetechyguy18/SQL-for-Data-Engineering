The `LAST_VALUE()` function is an SQL window function that retrieves the very last value in an ordered set of rows.

While it sounds straightforward, **`LAST_VALUE()` is famous for being the most misunderstood function in SQL** because of how it interacts with SQL's default sliding window frame.

---

## 1. ⚠️ The Infamous `LAST_VALUE()` Trap

If you write `LAST_VALUE()` the same way you write `FIRST_VALUE()`, **it will give you the wrong answer.** Look at this broken query:

```sql
-- ❌ THIS WILL NOT WORK AS EXPECTED
SELECT first_name, salary,
       LAST_VALUE(salary) OVER (ORDER BY salary ASC) AS lowest_salary
FROM employees;

```

Instead of returning the absolute last salary for every row, it will just repeat the current row's salary.

### Why does this happen?

When you add `ORDER BY` to a window function, SQL quietly applies a default window frame:
`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`

This means as SQL moves down the table, the "window" stops at the **current row**. To the database, the current row *is* the last row it can see.

---

## 2. The Fix: Overriding the Window Frame

To make `LAST_VALUE()` look all the way to the bottom of the dataset or partition, you must explicitly expand the window frame to search from the absolute beginning (`UNBOUNDED PRECEDING`) to the absolute end (`UNBOUNDED FOLLOWING`).

```sql
SELECT 
    department_id,
    first_name,
    salary,
    -- We force the window to look at the entire department from top to bottom
    LAST_VALUE(salary) OVER (
        PARTITION BY department_id 
        ORDER BY salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS lowest_salary_in_dept
FROM employees
WHERE department_id IS NOT NULL;

```

### The Output Matrix

Now that the window isn't blindly stopping at the current row, it correctly maps the absolute last value (the lowest salary because we sorted by `DESC`) to every single row:

| department_id | first_name | salary | lowest_salary_in_dept | Analytical Value |
| --- | --- | --- | --- | --- |
| **1** | Arthur | $150,000.00 | **$95,000.00** | Correctly spots Guinevere's floor |
| **1** | Guinevere | $95,000.00 | **$95,000.00** | Stays locked on the bottom value |
| **2** | Merlin | $110,000.00 | **$65,000.00** | Correctly spots Gawain's floor |
| **2** | Lancelot | $95,000.00 | **$65,000.00** | Stays locked on the bottom value |
| **2** | Gawain | $65,000.00 | **$65,000.00** | Stays locked on the bottom value |

---

## 3. Alternative Hack: Use `FIRST_VALUE()` Instead

Because the window frame rules for `LAST_VALUE()` require adding a long, clunky string of text to your query, most experienced SQL developers avoid it entirely.

Instead, they use **`FIRST_VALUE()`** and simply **flip the sorting order** (`ASC` to `DESC` or vice versa) inside the `ORDER BY` clause.

These two queries yield the exact same result, but the second one is much cleaner and less prone to framing mistakes:

```sql
-- Method 1: Using LAST_VALUE (Clunky)
LAST_VALUE(salary) OVER (ORDER BY salary DESC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)

-- Method 2: Using FIRST_VALUE (Clean & Elegant)
FIRST_VALUE(salary) OVER (ORDER BY salary ASC)

```