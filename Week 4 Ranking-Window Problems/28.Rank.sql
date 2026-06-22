The `RANK()` function is a window function that assigns a ranking integer to each row within a result set partition, based on a specific column value.

The defining characteristic of `RANK()` is that **it handles ties by giving identical rows the same rank, but it skips the subsequent numbers in the sequence** to account for those duplicates.

---

## 1. The Syntax Blueprint

```sql
RANK() OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
)

```

---

## 2. Practical Examples

Using the unified database setup we built earlier, let's look at how `RANK()` treats duplicate values.

### Example A: Global Salary Ranking (Handling Ties)

In our table, both **Guinevere** and **Lancelot** earn the exact same salary ($95,000.00). Watch how `RANK()` behaves:

```sql
SELECT 
    RANK() OVER (ORDER BY salary DESC) AS salary_rank,
    first_name, 
    last_name, 
    salary
FROM employees;

```

**The Output Matrix:**

| salary_rank | first_name | last_name | salary | Note |
| --- | --- | --- | --- | --- |
| 1 | Arthur | Pendragon | $150,000.00 | Highest |
| 2 | Merlin | Ambrose | $110,000.00 | Second |
| **3** | Guinevere | LeFay | $95,000.00 | **Tie** |
| **3** | Lancelot | DuLac | $95,000.00 | **Tie** |
| **5** | Evan | Martinez | $85,000.00 | ⚠️ **Rank 4 is skipped!** |
| 6 | Gawain | Orkney | $65,000.00 | Resumes sequence |

> **Why did it skip to 5?** Because two people held rank 3, they occupied two positions (the 3rd and 4th rows of data). The system pushes the next unique salary down to rank 5.

### Example B: Ranking within Departments (`PARTITION BY`)

If you want the ranking to reset back to 1 for each individual team, add `PARTITION BY`:

```sql
SELECT 
    department_id,
    RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) AS dept_salary_rank,
    first_name, 
    salary
FROM employees;

```

---

## 3. The Window Function Showdown: Ties Compared

To make sure you choose the right tool for your specific analytical query, look at how the three primary numbering functions calculate ranks side-by-side using the exact same tie data:

| Salary Data | `ROW_NUMBER()` | `RANK()` (This Topic) | `DENSE_RANK()` |
| --- | --- | --- | --- |
| **$150k** | 1 | **1** | 1 |
| **$95k (Tie)** | 2 | **2** | 2 |
| **$95k (Tie)** | 3 | **2** | 2 |
| **$85k** | 4 | **4** *(Skips 3)* | **3** *(No Skip)* |

### 💡 Summary Rule of Thumb

* Use **`ROW_NUMBER()`** when you need a strict running sequential tally (like pagination layout indexes).
* Use **`RANK()`** when you want olympic-style placement scores (e.g., if there are two Gold medal winners, the next person gets Bronze, skipping Silver).
* Use **`DENSE_RANK()`** when you want sequential classification tiers without missing values (like structural salary brackets).