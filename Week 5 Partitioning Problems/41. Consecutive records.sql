Handling **consecutive records** in SQL typically means finding rows that follow a specific chronological or sequential order—such as identifying 3 consecutive days of stock price increases, detecting consecutive login streaks for a user, or finding consecutive empty seats in a theater.

To solve this, we rely on window functions like `LEAD()`, `LAG()`, or `ROW_NUMBER()`.

---

## 1. Setup: The Continuous Login Problem

Let's look at a classic interview and real-world analytics problem: **Finding users who logged in for 3 consecutive days.**

Imagine we have a `user_logins` table:

```sql
CREATE TABLE user_logins (
    user_id INT,
    login_date DATE
);

INSERT INTO user_logins VALUES 
(1, '2026-01-01'), -- Day 1 (Streak)
(1, '2026-01-02'), -- Day 2 (Streak)
(1, '2026-01-03'), -- Day 3 (Streak achieved!)
(1, '2026-01-06'), -- Gap broke the streak
(2, '2026-01-01'),
(2, '2026-01-03'); -- Not consecutive

```

---

## 2. Solution Method A: The Multi-Lookahead Look (`LEAD`)

If you specifically need to find a small, fixed number of consecutive events (like 3 days in a row), the most straightforward method is to use `LEAD()` to peek into the next row, and the row after that.

```sql
SELECT DISTINCT user_id
FROM (
    SELECT 
        user_id,
        login_date,
        -- Fetch the date of the next login row
        LEAD(login_date, 1) OVER (PARTITION BY user_id ORDER BY login_date) AS next_login,
        -- Fetch the date of the login row 2 steps ahead
        LEAD(login_date, 2) OVER (PARTITION BY user_id ORDER BY login_date) AS login_after_next
    FROM user_logins
) AS LoginGaps
-- Check if the dates are exactly 1 day and 2 days apart from the current row
WHERE next_login = login_date + INTERVAL 1 DAY
  AND login_after_next = login_date + INTERVAL 2 DAY;

```

---

## 3. Solution Method B: The "Gaps & Islands" Trick (For Dynamic Streak Lengths)

What if you want to find users with a consecutive streak of 5 days, 10 days, or simply want to find their *longest* streak? Peeking ahead with multiple `LEAD()` functions becomes messy.

Instead, we use a famous advanced technique: subtracting a sequential `ROW_NUMBER()` from the actual calendar date.

### How the Math Works:

If dates are consecutive, they increase by 1 day at a time. A `ROW_NUMBER()` also increases by 1 for every row. Because both metrics increase at the exact same rate, **subtracting them will yield a constant, identical "grouping date" value for that entire consecutive streak.**

```sql
WITH StreakGroups AS (
    SELECT 
        user_id,
        login_date,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn,
        -- SQL Server Magic Formula: Subtracting rn days from the login_date
        DATEADD(day, -ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date), login_date) AS streak_group_id
    FROM user_logins
)
-- Group by the calculated group ID to find streak lengths
SELECT 
    user_id,
    MIN(login_date) AS streak_start,
    MAX(login_date) AS streak_end,
    COUNT(*) AS consecutive_days
FROM StreakGroups
GROUP BY user_id, streak_group_id
HAVING COUNT(*) >= 3
ORDER BY user_id, streak_start;-- Filter for streaks of 3 or more days

```

### The Intermediate Grouping Matrix Revealed:

Look at how beautifully the data segments itself into a constant `streak_group_id` for User 1, making it incredibly easy to aggregate:

| user_id | login_date | rn | login_date - rn (streak_group_id) | Status |
| --- | --- | --- | --- | --- |
| 1 | 2026-01-01 | 1 | **2025-12-31** | 🏝️ *Island (Consecutive)* |
| 1 | 2026-01-02 | 2 | **2025-12-31** | 🏝️ *Island (Consecutive)* |
| 1 | 2026-01-03 | 3 | **2025-12-31** | 🏝️ *Island (Consecutive)* |
| 1 | 2026-01-06 | 4 | 2026-01-02 *(Value Changed!)* | 🌊 *Gap broke the continuity* |

---

## 💡 Summary Checklist for Consecutive Records

* **Use the `LEAD/LAG` method** when you have a very rigid, small threshold (e.g., exactly 2 consecutive failed login attempts).
* **Use the `ROW_NUMBER` subtraction method (Gaps & Islands)** when you need to calculate dynamic, variable lengths of time-series streaks or find ranges of consecutive empty integers.