The `ROW_NUMBER()` function is an SQL window function that assigns a unique, sequential integer to each row in your result set, starting at 1 for the first row.

Unlike a standard auto-incrementing ID, row numbers are calculated **on the fly** based on how you sort the data in your query.

---

## 1. The Syntax Blueprint

```sql
ROW_NUMBER() OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
)

```

* **`ORDER BY` (Required):** Tells the function how to sequence the numbers (e.g., sort by salary from highest to lowest before numbering).
* **`PARTITION BY` (Optional):** Resets the row numbering back to 1 whenever the value in the specified column changes (e.g., start numbering from 1 again for each new department).

---

## 2. Practical Examples

Using the unified database setup we built earlier, here is how you can use `ROW_NUMBER()`.

### Example A: Basic Table Numbering

This query numbers every employee in the company based on their hire date or salary sequence.

```sql
SELECT 
    ROW_NUMBER() OVER (ORDER BY salary DESC) AS unique_row,
    first_name, 
    last_name, 
    salary
FROM employees;

```

### Example B: Numbering Inside Groups (`PARTITION BY`)

This query numbers employees within their specific departments. The highest-paid person in *each* department gets row number 1.

```sql
SELECT 
    department_id,
    ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) AS dept_row_num,
    first_name, 
    salary
FROM employees;

```

---

## 3. Top Business Use Cases

### 1. Pagination (Fetching Page 1, Page 2, etc.)

Web applications use `ROW_NUMBER()` to slice massive tables into digestible pages. By wrapping the row number query in a subquery, you can request specific row brackets:

```sql
SELECT * FROM (
    SELECT ROW_NUMBER() OVER (ORDER BY employee_id) AS row_num, * FROM employees
) AS TempTable
WHERE row_num BETWEEN 11 AND 20; -- Fetches exactly Page 2 (items 11-20)

```

### 2. Finding the "Latest" or "Top" Record per Group

If you want to find the single highest-paid employee in every department, you look for `dept_row_num = 1`:

```sql
WITH RankedEmployees AS (
    SELECT department_id, first_name, salary,
           ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) AS rn
    FROM employees
)
SELECT department_id, first_name, salary 
FROM RankedEmployees 
WHERE rn = 1;

```

---

## 💡 `ROW_NUMBER()` vs `RANK()` vs `DENSE_RANK()`

It is vital to understand how these three functions handle identical values (ties). If two employees have the exact same salary of $95,000, look at how the numbering changes:

| Function | Output Sequence | Behavior with Ties |
| --- | --- | --- |
| **`ROW_NUMBER()`** | `1, 2, 3, 4` | **Strictly sequential.** It assigns different numbers randomly to ties. |
| **`RANK()`** | `1, 2, 2, 4` | **Shares ranks.** Duplicate values get the same rank, and it **skips** the next numbers. |
| **`DENSE_RANK()`** | `1, 2, 2, 3` | **Shares ranks.** Duplicate values get the same rank, but it **never skips** numbers. |