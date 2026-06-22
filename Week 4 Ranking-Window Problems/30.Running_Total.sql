A **Running Total** (also known as a cumulative sum) calculates a continuous, accumulating sum of a numeric column as you move down the rows of a dataset. Each row's value is added to the sum of all previous rows.

In SQL, the most efficient and standard way to calculate a running total is by using the `SUM()` aggregate function as a **window function** combined with an `OVER()` clause.

---

## 1. The Syntax Blueprint

```sql
SUM(column_to_add) OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
)

```

* **`SUM(column_to_add)`**: The numeric column you want to continuously accumulate.
* **`ORDER BY` (Required)**: Tells SQL the chronological or sequential order in which to add the rows.
* **`PARTITION BY` (Optional)**: Resets the running total back to zero whenever the value in this column changes (e.g., tracking a running total of expenses separately for each department).

---

## 2. Practical Examples

Let's use our `employees` table setup to look at how a running total computes data.

### Example A: Global Running Total (Company Payout Progression)

This query calculates a running tally of our total salary expenditures, ordering the employees from the lowest ID to the highest.

```sql
SELECT 
    employee_id,
    first_name,
    salary,
    SUM(salary) OVER (ORDER BY employee_id) AS running_total_payout
FROM employees;

```

**The Output Matrix:**

| employee_id | first_name | salary | running_total_payout | How it works |
| --- | --- | --- | --- | --- |
| 1 | Arthur | $150,000.00 | **$150,000.00** | $150,000.00 (Base) |
| 2 | Merlin | $110,000.00 | **$260,000.00** | $150,000.00 + $110,000.00 |
| 3 | Guinevere | $95,000.00 | **$355,000.00** | $260,000.00 + $95,000.00 |
| 4 | Lancelot | $95,000.00 | **$450,000.00** | $355,000.00 + $95,000.00 |

### Example B: Partitioned Running Total (Budget Tracking per Department)

If you want the accumulation to calculate independently inside each individual department and reset when a new department appears, add `PARTITION BY`:

```sql
SELECT 
    department_id,
    employee_id,
    first_name,
    salary,
    SUM(salary) OVER (
        PARTITION BY department_id 
        ORDER BY employee_id
    ) AS dept_running_total
FROM employees
WHERE department_id IS NOT NULL;

```

---

## 💡 Crucial Performance Tip: Watch Out for Duplicates in `ORDER BY`

If you sort your running total using a column that has duplicate values (like sorting by `salary` instead of `employee_id`), SQL's default behavior is to add **all identical values together simultaneously** for that step, rather than line-by-line.

Look at what happens if we sort by `salary` where there is a tie:

```sql
-- ⚠️ Can cause unintended grouping jumps on ties
SUM(salary) OVER (ORDER BY salary DESC)

```

To guarantee a strict, line-by-line running total when ties are possible, always add a unique tie-breaker column (like a primary key ID) to your sorting criteria:

```sql
--  Safe and completely predictable line-by-line tally
SUM(salary) OVER (ORDER BY salary DESC, employee_id ASC)

```