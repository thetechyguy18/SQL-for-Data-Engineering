**Streak calculations** are a specific implementation of the **Gaps and Islands problem**. Whether you are tracking a user's Duolingo streak, fitness app workouts, or consecutive days a sales target was hit, your query needs to identify continuous blocks of activity and measure their lengths.

---

## 1. Setup: The Daily Activity Log

Let's look at an activity log where User 1 has an active 3-day streak, misses a few days, and then logs another single day.

```sql
CREATE TABLE activity_log (
    user_id INT,
    activity_date DATE
);

INSERT INTO activity_log VALUES 
(1, '2026-01-01'), -- Streak Day 1
(1, '2026-01-02'), -- Streak Day 2
(1, '2026-01-03'), -- Streak Day 3
-- Gaps on Jan 4 and 5
(1, '2026-01-06'); -- New Streak Day 1

```

---

## 2. Query 1: Finding the Longest Streak Per User

To find the all-time historic record streak for every user, we use the standard `Date - ROW_NUMBER()` subtraction trick to group the continuous blocks together, and then pull the max count.

```sql
WITH UniqueDates AS (
    -- Deduplicate just in case there are multiple activities on the same day
    SELECT DISTINCT user_id, activity_date FROM activity_log
),
IslandGroups AS (
    SELECT 
        user_id,
        activity_date,
        -- Subtracting a sequential count from a consecutive date creates a static anchor date
        activity_date - INTERVAL (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY activity_date)) DAY AS streak_id
    FROM UniqueDates
),
StreakLengths AS (
    -- Calculate the length of every isolated streak group
    SELECT 
        user_id,
        COUNT(*) AS streak_length,
        MIN(activity_date) AS streak_start,
        MAX(activity_date) AS streak_end
    FROM IslandGroups
    GROUP BY user_id, streak_id
)
-- Pull only the longest streak achieved by each user
SELECT 
    user_id, 
    MAX(streak_length) AS longest_streak_days
FROM StreakLengths
GROUP BY user_id;

```

---

## 3. Query 2: Finding the *Current* Active Streak

In production apps, users want to see their **current active streak** right now. This is trickier because a historic streak doesn't matter if they didn't log in today or yesterday.

To calculate this, we check if the `MAX(activity_date)` of a streak group is equal to today's date (or yesterday's date, to give them a grace period for the current day).

```sql
WITH UniqueDates AS (
    SELECT DISTINCT user_id, activity_date FROM activity_log
),
IslandGroups AS (
    SELECT 
        user_id,
        activity_date,
        activity_date - INTERVAL (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY activity_date)) DAY AS streak_id
    FROM UniqueDates
),
CurrentStreakCheck AS (
    SELECT 
        user_id,
        COUNT(*) AS streak_length,
        MAX(activity_date) AS last_active_date
    FROM IslandGroups
    GROUP BY user_id, streak_id
)
SELECT 
    user_id,
    -- If they haven't been active today (2026-06-22) or yesterday, their current active streak is 0
    CASE 
        WHEN last_active_date >= CURRENT_DATE - INTERVAL 1 DAY THEN streak_length 
        ELSE 0 
    END AS current_active_streak
FROM CurrentStreakCheck;

```

---

## 💡 Summary Rule of Thumb

* **Longest Streak:** Group by your `streak_id` calculation, look at the counts, and pull the `MAX(count)`.
* **Current Streak:** Do the exact same grouping, but filter out groups where the latest date in the streak fails to reach `CURRENT_DATE`.