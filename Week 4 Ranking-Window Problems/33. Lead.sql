The `LEAD()` function is an SQL window function that allows you to look ahead into subsequent rows of a dataset and fetch data from a future row without having to perform a complex self-join.

It is highly useful for calculating time-to-event metrics, periods between consecutive transactions, or tracking sequential status changes.

---

## 1. The Syntax Blueprint

```sql
LEAD(column_to_fetch [, offset] [, default_value]) OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
)

```

* **`column_to_fetch`**: The column whose future value you want to look up.
* **`offset` (Optional)**: How many rows ahead to look. The default is `1` (the next row).
* **`default_value` (Optional)**: What value to display if the look-ahead goes past the end of the table. The default is `NULL`.

---

## 2. Practical Example: Tracking Next Highest Salary

Using the unified `employees` table we set up earlier, let's look down our payroll list (ordered from lowest to highest salary) and use `LEAD()` to display what the next salary step up looks like.

```sql
SELECT 
    employee_id,
    first_name,
    salary,
    LEAD(salary, 1, 0.00) OVER (ORDER BY salary ASC) AS next_higher_salary
FROM employees;

```

### The Output Matrix

| employee_id | first_name | salary | next_higher_salary | How it works |
| --- | --- | --- | --- | --- |
| 6 | Gawain | $65,000.00 | **$65,000.00** | Looks ahead to row 2 |
| 5 | Gawain | $65,000.00 | **$85,000.00** | Looks ahead to row 3 |
| 7 | Evan | $85,000.00 | **$95,000.00** | Looks ahead to row 4 |
| 3 | Guinevere | $95,000.00 | **$95,000.00** | Looks ahead to row 5 |
| 4 | Lancelot | $95,000.00 | **$110,000.00** | Looks ahead to row 6 |
| 2 | Merlin | $110,000.00 | **$150,000.00** | Looks ahead to row 7 |
| 1 | Arthur | $150,000.00 | **$0.00** | No rows left! Reverts to our default value. |

---

## 3. Real-World Analytics Scenarios

### A. Finding Differences Between Consecutive Rows

A classic business challenge is calculating the delta or increase between items. For example, finding out how much more money a manager makes compared to the employee directly under them on the pay scale:

```sql
SELECT 
    first_name,
    salary,
    LEAD(salary) OVER (ORDER BY salary ASC) - salary AS salary_gap_to_next_tier
FROM employees;

```

### B. Segmented Tracking (`PARTITION BY`)

If you want to track sequence jumps independently inside individual departments without cross-contaminating teams, add a partition:

```sql
SELECT 
    department_id,
    first_name,
    salary,
    LEAD(salary) OVER (PARTITION BY department_id ORDER BY salary ASC) AS next_dept_salary
FROM employees;

```

---

## 💡 Quick Recall: `LEAD()` vs `LAG()`

* **`LEAD()`** looks **forward** into the future. It pulls data from rows below the current cursor position.
* **`LAG()`** looks **backward** into history. It pulls data from rows above the current cursor position.