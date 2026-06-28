-- Dealing with **missing dates** is one of the most common data cleaning challenges in SQL.

-- When you generate a time-series report (like daily sign-ups or revenue), a standard `GROUP BY date` query will completely omit days that had zero activity. This leaves gaps in your timeline, which can break charts or calculation metrics.

-- To solve this, you must **generate a continuous timeline of dates** and then `LEFT JOIN` your actual data table to that timeline.

-- ---

-- ## 1. Setup (The Problem)

-- Let's look at a quick example. Imagine we have a `registrations` table where no users signed up on January 2nd or January 4th.

-- ```sql
CREATE TABLE registrations (
    reg_date DATE,
    user_count INT
);

INSERT INTO registrations VALUES 
('2026-01-01', 5),
('2026-01-03', 3),
('2026-01-05', 8);

```

-- If you run a basic query, days `02` and `04` simply do not exist in the output dataset.

-- ---

-- ## 2. The Solution (Filling the Gaps)

-- By creating a dynamic date sequence on the fly and mapping our table onto it, we can fill those empty voids with `0` using the `COALESCE()` function.

-- ### PostgreSQL Solution

-- ```sql
SELECT 
    timeline.calendar_date,
    COALESCE(r.user_count, 0) AS final_user_count
FROM (
    -- Generate the master baseline calendar
    SELECT generate_series('2026-01-01'::timestamp, '2026-01-05'::timestamp, '1 day')::date AS calendar_date
) timeline
LEFT JOIN registrations r ON timeline.calendar_date = r.reg_date
ORDER BY timeline.calendar_date;

```

-- ### MySQL 8.0+ / SQL Server Solution

-- ```sql
WITH Timeline AS (
    -- 1. Base Case / Anchor Member
    SELECT CAST('2026-01-01' AS DATE) AS calendar_date
    
    UNION ALL
    
    -- 2. Recursive Member (Using DATEADD instead of INTERVAL)
    SELECT DATEADD(day, 1, calendar_date)
    FROM Timeline
    -- 3. Termination Condition
    WHERE calendar_date < CAST('2026-01-05' AS DATE)
)
SELECT 
    t.calendar_date,
    COALESCE(r.user_count, 0) AS final_user_count
FROM Timeline t
LEFT JOIN registrations r ON t.calendar_date = r.reg_date
ORDER BY t.calendar_date;
```

-- ---

-- ## 3. The Before vs. After Results Matrix

-- Look at how the output changes from a broken timeline to a clean, continuous dataset ready for analytics dashboards:

-- | calendar_date (Standard Query) | user_count |  | calendar_date (Left Join Query) | final_user_count |
-- | --- | --- | --- | --- | --- |
-- | 2026-01-01 | 5 |  | 2026-01-01 | 5 |
-- | *Missing from DB!* | *Gap* | ➡️ | **2026-01-02** | **0** *(Filled!)* |
-- | 2026-01-03 | 3 |  | 2026-01-03 | 3 |
-- | *Missing from DB!* | *Gap* | ➡️ | **2026-01-04** | **0** *(Filled!)* |
-- | 2026-01-05 | 8 |  | 2026-01-05 | 8 |

-- ---

-- ## 💡 Key Design Rules

-- 1. **Always Use `LEFT JOIN**`: The generated date series *must* be the left table. If you use an `INNER JOIN`, you will instantly revert to filtering out the missing dates.
-- 2. **Never Filter via the Right Table in `WHERE**`: If you add filter constraints on your data table (e.g., `WHERE r.status = 'Active'`), it will convert your Left Join back into an Inner Join, wiping away the missing dates again. Place those filters directly inside the `ON` clause or use a subquery instead.
-- 3. **The Role of `COALESCE()**`: `COALESCE(column, 0)` checks if a value is `NULL` (which happens for any unmatched date during a Left Join) and swaps it for a zero or default value of your choice.