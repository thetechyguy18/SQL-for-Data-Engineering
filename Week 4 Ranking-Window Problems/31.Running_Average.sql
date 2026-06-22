A **Running Average** (also known as a cumulative average or moving average) calculates a rolling average of a numeric column as you move sequentially down the rows of a dataset.

Just like a running total, each row's running average takes into account the current row's value plus all the values that came before it. In SQL, this is achieved by using the `AVG()` aggregate function as a **window function**.

---

## 1. The Syntax Blueprint

```sql
AVG(column_to_average) OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
    [ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW]
)

```

> 💡 **Note on SQL Defaults:** When you use `ORDER BY` inside a window function, SQL automatically assumes you want to calculate from the very beginning of the dataset up to the **current row** (`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`). You rarely have to type that long framing clause out explicitly.

---

## 2. Practical Examples

Using the unified database setup we built earlier, let's look at how a running average updates row-by-row.

### Example A: Global Running Average (Salary Trend Line)

This query calculates the average employee salary dynamically as each new hire (ordered by `employee_id`) is added to the payroll.

```sql
SELECT 
    employee_id,
    first_name,
    salary,
    AVG(salary) OVER (ORDER BY employee_id) AS running_avg_salary
FROM employees;

```

**The Output Matrix:**

| employee_id | first_name | salary | running_avg_salary | How it works |
| --- | --- | --- | --- | --- |
| 1 | Arthur | $150,000.00 | **$150,000.00** | $150k / 1 |
| 2 | Merlin | $110,000.00 | **$130,000.00** | ($150k + $110k) / 2 |
| 3 | Guinevere | $95,000.00 | **$118,333.33** | ($150k + $110k + $95k) / 3 |
| 4 | Lancelot | $95,000.00 | **$112,500.00** | ($150k + $110k + $95k + $95k) / 4 |

### Example B: Partitioned Running Average (Department Tracking)

To track how the salary average shifts independently inside each specific department, apply a `PARTITION BY` clause:

```sql
SELECT 
    department_id,
    employee_id,
    first_name,
    salary,
    AVG(salary) OVER (
        PARTITION BY department_id 
        ORDER BY employee_id
    ) AS dept_running_avg
FROM employees
WHERE department_id IS NOT NULL;

```

---

## 3. Advanced Variant: Moving Average (Rolling Window)

A *running* average calculation looks back at everything since day one. However, in financial or analytics reporting, you often want a **Moving Average** (e.g., a 3-day or 3-row moving average) which only averages a specific **sliding window** of recent records.

To strictly restrict the frame, modify the `ROWS` constraint:

```sql
-- Calculates an average using only the CURRENT row and the 2 rows directly above it
SELECT 
    employee_id,
    first_name,
    salary,
    AVG(salary) OVER (
        ORDER BY employee_id 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS three_row_moving_avg
FROM employees;

```

### 💡 Summary Rule of Thumb

* Use a **Running Average** (`ORDER BY`) when you want to measure the cumulative path of an entire dataset over its lifespan.
* Use a **Moving Average** (`ROWS BETWEEN X PRECEDING...`) when you want to smooth out volatile short-term spikes in transactional data (like daily stock prices or website traffic).