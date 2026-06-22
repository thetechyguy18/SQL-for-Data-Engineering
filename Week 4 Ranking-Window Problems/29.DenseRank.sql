The `DENSE_RANK()` function is a window function that assigns a sequential ranking integer to each row within a result set partition, based on a specific column value.

Like `RANK()`, it gives identical values the same rank. However, its defining feature is that **it never skips numbers in the ranking sequence.** The next unique value always gets the very next integer in line ($1, 2, 2, 3...$).

---

## 1. The Syntax Blueprint

```sql
DENSE_RANK() OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
)

```

---

## 2. Practical Example: Global Salary Ranking

Let's apply `DENSE_RANK()` to our unified employee dataset where **Guinevere** and **Lancelot** share the exact same salary of $95,000.00.

```sql
SELECT 
    DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_dense_rank,
    first_name, 
    last_name, 
    salary
FROM employees;

```

### The Output Matrix

| salary_dense_rank | first_name | last_name | salary | Note |
| --- | --- | --- | --- | --- |
| 1 | Arthur | Pendragon | $150,000.00 | Highest |
| 2 | Merlin | Ambrose | $110,000.00 | Second |
| **3** | Guinevere | LeFay | $95,000.00 | **Tie** |
| **3** | Lancelot | DuLac | $95,000.00 | **Tie** |
| **4** | Evan | Martinez | $85,000.00 | **No Skip! Gets the next consecutive rank.** |
| 5 | Gawain | Orkney | $65,000.00 | Sequence continues cleanly |

---

## 3. Why `DENSE_RANK()` is Essential for Nth Value Queries

`DENSE_RANK()` is the undisputed choice when you need to find the **$N\text{-th}$ highest value** (like the 2nd or 3rd highest salary) when ties exist in your data.

If you used a standard `RANK()` function on the data above and looked for the **4th highest salary**, your query would return **nothing** because `RANK()` completely skips number 4. By using `DENSE_RANK()`, you guarantee a continuous, predictable list of ranking tiers:

```sql
-- Find the 4th highest distinct salary tier in the company
WITH RankedSalaries AS (
    SELECT first_name, last_name, salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS dr
    FROM employees
)
SELECT first_name, last_name, salary 
FROM RankedSalaries 
WHERE dr = 4;

```

*Expected Result: Evan Martinez ($85,000.00)*

---

## 💡 Quick Recall: The Big Three Side-by-Side

* **`ROW_NUMBER()`**: Continuous sequence (`1, 2, 3, 4`). Completely ignores ties.
* **`RANK()`**: Olympic sequence (`1, 2, 2, 4`). Shares numbers on ties, then skips ahead.
* **`DENSE_RANK()`**: Compact sequence (`1, 2, 2, 3`). Shares numbers on ties, **never** skips ahead.