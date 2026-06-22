The `PARTITION BY` clause is a powerful sub-clause used exclusively inside SQL **Window Functions** (like `ROW_NUMBER()`, `SUM()`, `AVG()`, `LAG()`, or `LEAD()`).

Think of `PARTITION BY` as a **`GROUP BY` clause that does not collapse your rows**. It divides your dataset into smaller, independent groups (partitions), runs a calculation across each group, and keeps every single individual row visible in the final output.

---

## 1. Core Visual Concept: `GROUP BY` vs `PARTITION BY`

Understanding the structural difference between these two operations is the secret to mastering advanced SQL analytics:

* **`GROUP BY`**: Collapses your rows. If you have 5 employees in a department, it squashes them into **1 row** to output a single summary value (like a total or average).
* **`PARTITION BY`**: Retains your rows. If you have 5 employees, it outputs all **5 rows** separately, but appends the group's summary calculation next to each individual person.

---

## 2. Practical Examples using our Dataset

Let's use our `employees` table to look at `PARTITION BY` in action across different window functions.

### Example A: Running Statistics side-by-side with Details

Imagine you need to display each employee's name and salary, but you *also* want to display their department's average salary right next to them so you can see who is paid above or below the team average.

```sql
SELECT 
    department_id,
    first_name,
    salary,
    -- Calculates the average salary exclusively for the current employee's department
    AVG(salary) OVER(PARTITION BY department_id) AS dept_average_salary
FROM employees
WHERE department_id IS NOT NULL;

```

**The Output Matrix:**

| department_id | first_name | salary | dept_average_salary | Behavioral Breakdown |
| --- | --- | --- | --- | --- |
| **1** | Arthur | $150,000.00 | **$122,500.00** | Calculated from Dept 1 only |
| **1** | Guinevere | $95,000.00 | **$122,500.00** | Calculated from Dept 1 only |
| **2** | Merlin | $110,000.00 | **$85,000.00** | 🔄 **Partition Resets!** Calculated from Dept 2 |
| **2** | Lancelot | $95,000.00 | **$85,000.00** | Calculated from Dept 2 only |
| **2** | Gawain | $65,000.00 | **$85,000.00** | Calculated from Dept 2 only |

### Example B: Sequential Numbering within Groups

If you want to use `ROW_NUMBER()` or `RANK()` but want the sequence count to **reset back to 1** every time a new department begins, you partition by that department:

```sql
SELECT 
    department_id,
    first_name,
    salary,
    -- Numbers employees 1, 2, 3... starting fresh inside each department
    ROW_NUMBER() OVER(PARTITION BY department_id ORDER BY salary DESC) AS dept_rank
FROM employees
WHERE department_id IS NOT NULL;

```

---

## 3. When to use `PARTITION BY` (Quick Checklist)

You should reach for `PARTITION BY` whenever a business request uses the words **"Per"**, **"Each"**, or **"Within every"** while still requiring row-level detail:

* Find the top 3 items sold *within each product category*.
* Calculate a running total of deposits *per individual bank account*.
* Find the time gap between consecutive logins *for each distinct user*.