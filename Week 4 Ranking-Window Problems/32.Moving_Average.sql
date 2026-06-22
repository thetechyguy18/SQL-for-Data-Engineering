While a **Running Average** calculates a cumulative baseline from the very first row down to the current row, a **Moving Average** restricts its calculation to a **specific sliding window** of rows (e.g., the last 3 days, the last 7 rows).

It is a vital tool in financial and web analytics used to smooth out short-term data spikes and highlight true underlying trends.

---

## 1. The Syntax Blueprint

To create a sliding window, you must explicitly define the window frame using the `ROWS` clause inside your window function:

```sql
AVG(column_to_average) OVER (
    [PARTITION BY column_to_group]
    ORDER BY column_to_sort [ASC | DESC]
    ROWS BETWEEN X PRECEDING AND CURRENT ROW
)

```

* **`X PRECEDING`**: How many historical rows *before* the current row to include in the average.
* **`CURRENT ROW`**: Includes the data from the active row itself.

---

## 2. Practical Example: A 3-Row Moving Average

Let's look at how a 3-row moving average (the current row + the 2 rows directly above it) dynamically shifts across our employee dataset.

```sql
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

### The Step-by-Step Execution Matrix

| employee_id | first_name | salary | three_row_moving_avg | How the Window Slides |
| --- | --- | --- | --- | --- |
| 1 | Arthur | $150,000 | **$150,000.00** | Only 1 row available: `($150k) / 1` |
| 2 | Merlin | $110,000 | **$130,000.00** | Only 2 rows available: `($150k + $110k) / 2` |
| 3 | Guinevere | $95,000 | **$118,333.33** | Full window achieved: `($150k + $110k + $95k) / 3` |
| 4 | Lancelot | $95,000 | **$100,000.00** | **Window drops Arthur!** Averaging rows 2, 3, 4: `($110k + $95k + $95k) / 3` |
| 5 | Gawain | $65,000 | **$85,000.00** | **Window drops Merlin!** Averaging rows 3, 4, 5: `($95k + $95k + $65k) / 3` |

---

## 3. Advanced Window Frames You Can Build

You aren't restricted to looking backward. SQL lets you frame rows ahead of you or create perfectly centered averages:

### A. Centered Moving Average (Peer Comparison)

Averages the row directly above, the current row, and the row directly below. This is great for checking if a value is an anomaly compared to its immediate neighbors.

```sql
ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING

```

### B. Unbounded Window (The Running Average Default)

Averages everything from the absolute start of the table up to your current position.

```sql
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW

```

### 💡 Key Difference Recap

* **Running Average:** The boundary expands. It gets heavier with data as it moves down the table because it never drops historical rows.
* **Moving Average:** The boundary physical slides. It maintains a constant size (e.g., always 3 items wide), dropping old data off the back as new data enters the front.