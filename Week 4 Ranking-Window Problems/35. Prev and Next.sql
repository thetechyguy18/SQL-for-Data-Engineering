When a business challenge requires you to fetch the **previous** and **next** records simultaneously—such as comparing a customer's current order with both their prior purchase and their subsequent purchase—you combine `LAG()` and `LEAD()` into a single query.

---

## 1. The Multi-Directional Query

Using our unified `employees` dataset, we can sort the company payroll from lowest to highest. By applying both functions at once, we can look backward and forward at the same time to see the adjacent salary brackets.

```sql
SELECT 
    first_name,
    salary,
    -- 1. Look BACKWARD 1 row to get the previous lower salary
    LAG(salary, 1, 0.00) OVER (ORDER BY salary ASC) AS previous_salary,
    
    -- 2. Look FORWARD 1 row to get the next higher salary
    LEAD(salary, 1, 0.00) OVER (ORDER BY salary ASC) AS next_salary
FROM employees;

```

---

## 2. The Output Matrix

Notice how the boundary rows (the absolute first and last records) safely handle the absence of historical or future data by reverting to our defined default value (`0.00`):

| first_name | salary | previous_salary | next_salary | Contextual Breakdown |
| --- | --- | --- | --- | --- |
| Gawain | $65,000.00 | **$0.00** | $65,000.00 | 🔝 **First Row:** No previous row exists. |
| Gawain | $65,000.00 | $65,000.00 | $85,000.00 | Middle Row |
| Evan | $85,000.00 | $65,000.00 | $95,000.00 | Middle Row |
| Guinevere | $95,000.00 | $85,000.00 | $95,000.00 | Middle Row |
| Lancelot | $95,000.00 | $95,000.00 | $110,000.00 | Middle Row |
| Merlin | $110,000.00 | $95,000.00 | $150,000.00 | Middle Row |
| Arthur | $150,000.00 | $110,000.00 | **$0.00** | 🔚 **Last Row:** No next row exists. |

---

## 3. Real-World Use Case: Identifying Time Gaps

A classic analytics problem is looking at a user's activity log and determining how much time passed between their **previous action** and their **next action**.

By partitioning by the user or department, you can isolate these timelines perfectly:

```sql
SELECT 
    department_id,
    first_name,
    salary,
    salary - LAG(salary, 1, salary) OVER (PARTITION BY department_id ORDER BY salary ASC) AS diff_from_previous,
    LEAD(salary, 1, salary) OVER (PARTITION BY department_id ORDER BY salary ASC) - salary AS diff_to_next
FROM employees
WHERE department_id IS NOT NULL;

```

---

## 💡 Quick Summary Checklist

* **`LAG()`**: Retrieves data from a row **above** the current row (History / Yesterday / Past).
* **`LEAD()`**: Retrieves data from a row **below** the current row (Future / Tomorrow / Next).
* **`PARTITION BY`**: Ensures that the "previous" and "next" calculations stay trapped within the same group (e.g., you won't accidentally pull a different department's data).