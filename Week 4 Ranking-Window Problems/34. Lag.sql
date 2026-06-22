The `LAG()` function is an SQL window function that allows you to look **backward** into previous rows of your dataset and fetch data from a historical row without having to execute a complex self-join.

It is a core tool for time-series analysis, used to calculate month-over-month growth, find differences between consecutive transactions, or track sequential events.

---

## 1. The Syntax Blueprint

```sql
LAG(column_to_fetch [, offset] [, default_value]) OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
)

```

* **`column_to_fetch`**: The column whose historical value you want to retrieve.
* **`offset` (Optional)**: How many rows backward to look. The default is `1` (the row directly above).
* **`default_value` (Optional)**: What value to display if the look-back goes past the beginning of the table. The default is `NULL`.

---

## 2. Practical Example: Tracking Previous Salaries

Using our unified `employees` table, let's sort our payroll from lowest to highest salary and use `LAG()` to pull the value of the salary tier directly below each employee.

```sql
SELECT 
    employee_id,
    first_name,
    salary,
    LAG(salary, 1, 0.00) OVER (ORDER BY salary ASC) AS previous_lower_salary
FROM employees;

```

### The Output Matrix

| employee_id | first_name | salary | previous_lower_salary | How it works |
| --- | --- | --- | --- | --- |
| 6 | Gawain | $65,000.00 | **$0.00** | First row! No history exists, so it uses our default. |
| 5 | Gawain | $65,000.00 | **$65,000.00** | Looks back to row 1 |
| 7 | Evan | $85,000.00 | **$65,000.00** | Looks back to row 2 |
| 3 | Guinevere | $95,000.00 | **$85,000.00** | Looks back to row 3 |
| 4 | Lancelot | $95,000.00 | **$95,000.00** | Looks back to row 4 |
| 2 | Merlin | $110,000.00 | **$95,000.00** | Looks back to row 5 |
| 1 | Arthur | $150,000.00 | **$110,000.00** | Looks back to row 6 |

---

## 3. Real-World Analytics Scenarios

### A. Calculating Growth or Variance (Deltas)

To calculate performance differences, cost increases, or growth step-ups, subtract the `LAG()` value from your current row value:

```sql
SELECT 
    first_name,
    salary,
    salary - LAG(salary) OVER (ORDER BY salary ASC) AS salary_increase_from_last_tier
FROM employees;

```

### B. Segmented Tracking (`PARTITION BY`)

If you are analyzing metrics that shouldn't cross-contaminate (like evaluating chronological changes *per department*), add the `PARTITION BY` clause:

```sql
SELECT 
    department_id,
    first_name,
    salary,
    LAG(salary) OVER (PARTITION BY department_id ORDER BY employee_id ASC) AS previous_dept_hire_salary
FROM employees
WHERE department_id IS NOT NULL;

```

---

## 💡 Quick Recall: `LAG()` vs `LEAD()`

* **`LAG()`** looks **backward** into history. It pulls data from rows above the current cursor position.
* **`LEAD()`** looks **forward** into the future. It pulls data from rows below the current cursor position.