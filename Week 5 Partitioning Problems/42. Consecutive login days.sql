Finding **consecutive login days** (user login streaks) is a classic data analysis challenge often referred to as a **Gaps and Islands** problem.

The primary hurdle is that simple grouping (`GROUP BY user_id`) collapses all dates together and destroys the timeline, whereas a standard `WHERE` clause cannot dynamically calculate a streak that resets when a user misses a day.

Here are the two best ways to solve this using our 2026 SQL toolkit.

---

## 1. Setup: The Login Ledger

Let's create a standard user activity table where User 1 has a 3-day consecutive streak, drops off, and logs in again later. User 2 has transactions but no consecutive days.

```sql
CREATE TABLE user_logins (
    user_id INT,
    login_date DATE
);

INSERT INTO user_logins VALUES 
(1, '2026-01-01'), -- Day 1 (Streak starts)
(1, '2026-01-02'), -- Day 2 (Streak continues)
(1, '2026-01-03'), -- Day 3 (Streak achieved!)
(1, '2026-01-06'), -- Gap! The streak broke.
(2, '2026-01-01'),
(2, '2026-01-03'); -- Missed Jan 2nd (Not consecutive)

```

---

## 2. The "Gaps & Islands" Magic Formula (Recommended)

To track a streak of *any* dynamic length, we use a brilliant mathematical trick: **Subtract a sequential `ROW_NUMBER()` from the actual calendar date.**

### 💡 Why this works:

* Consecutive dates increase by exactly **1 day** per row.
* A sequential row number increases by exactly **1 integer** per row.
* Because both values increase at the exact same rate, **subtracting them will yield a constant, identical anchor date for that specific consecutive streak.** The moment a user misses a day, the row number keeps counting up while the calendar date jumps forward, breaking the math and generating a new anchor date group.

```sql
WITH StreakGroups AS (
    SELECT 
        user_id,
        login_date,
        -- Generate a sequence count per user
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn,
        -- Subtract the row number from the date to create a unique Group Identifier
        login_date - INTERVAL (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date)) DAY AS streak_group_id
    FROM user_logins
)
-- Group by our calculated streak identifier to measure the boundaries of the streak
SELECT 
    user_id,
    MIN(login_date) AS streak_start_date,
    MAX(login_date) AS streak_end_date,
    COUNT(*) AS consecutive_days_logged_in
FROM StreakGroups
GROUP BY user_id, streak_group_id
HAVING COUNT(*) >= 3; -- Filter to only find streaks of 3 or more days

```

### The Intermediate Matrix Revealed

Look at how beautifully the calculation partitions User 1's records into a shared group identifier for their consecutive days:

| user_id | login_date | rn | login_date - rn (`streak_group_id`) | Status |
| --- | --- | --- | --- | --- |
| 1 | 2026-01-01 | 1 | **2025-12-31** | 🏝️ *Island (Consecutive)* |
| 1 | 2026-01-02 | 2 | **2025-12-31** | 🏝️ *Island (Consecutive)* |
| 1 | 2026-01-03 | 3 | **2025-12-31** | 🏝️ *Island (Consecutive)* |
| 1 | 2026-01-06 | 4 | **2026-01-02** *(Value Changed!)* | 🌊 *Gap broke the streak* |

---

## 3. Alternative: The Multi-Lookahead Method (`LEAD`)

If you are only scanning for a **fixed, hardcoded length of time** (e.g., you explicitly only care about users who hit exactly 3 consecutive days for a specific marketing badge), you can use the `LEAD()` window function to peek into the future rows.

```sql
SELECT DISTINCT user_id
FROM (
    SELECT 
        user_id,
        login_date,
        -- Look ahead to the next row
        LEAD(login_date, 1) OVER (PARTITION BY user_id ORDER BY login_date) AS day_2,
        -- Look ahead two rows
        LEAD(login_date, 2) OVER (PARTITION BY user_id ORDER BY login_date) AS day_3
    FROM user_logins
) AS Timeline
-- Verify if day 2 is exactly 1 day away, and day 3 is exactly 2 days away
WHERE day_2 = login_date + INTERVAL 1 DAY
  AND day_3 = login_date + INTERVAL 2 DAY;

```

### 🎯 Summary Selection

* Use the **`LEAD()` method** for small, rigid requirements (e.g., exactly 2 or 3 days).
* Use the **Gaps & Islands (`ROW_NUMBER`) method** for complex metrics, like building a user leaderboard based on their "longest active streak."