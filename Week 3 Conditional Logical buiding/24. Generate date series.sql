-- To generate a series of sequential dates on the fly (e.g., generating all 30 days of a month for a calendar or a sales report), the syntax varies significantly depending on the database engine you are using.

-- ---

-- ## 1. PostgreSQL (The Easiest Way)

-- PostgreSQL has a powerful built-in function called `generate_series()`. You simply provide the start date, end date, and the step interval.

-- ```sql
-- Generate a daily sequence for the first 10 days of January
SELECT generate_series(
    '2026-01-01'::timestamp, 
    '2026-01-10'::timestamp, 
    '1 day'::interval
)::date AS calendar_date;

```

---

-- ## 2. SQL Server (Using a Recursive CTE)

-- SQL Server doesn't have a native generation function, so we loop through the dates dynamically using a Recursive Common Table Expression (CTE).

-- ```sql
WITH DateSeries AS (
    -- Base Anchor: Start Date
    SELECT CAST('2026-01-01' AS DATE) AS calendar_date
    UNION ALL
    -- Recursive Step: Add 1 day until you hit the End Date
    SELECT DATEADD(day, 1, calendar_date)
    FROM DateSeries
    WHERE calendar_date < '2026-01-10'
)
SELECT calendar_date 
FROM DateSeries
-- Maxrecursion safety net (default limit is 100 loops unless specified)
OPTION (MAXRECURSION 366); 

```

---

-- ## 3. MySQL 8.0+ (Using a Recursive CTE)

-- Similar to SQL Server, modern versions of MySQL use a recursive CTE layout to build sequences out of thin air.

-- ```sql
WITH RECURSIVE DateSeries AS (
    -- Start Date
    SELECT '2026-01-01' AS calendar_date
    UNION ALL
    -- Increment Step
    SELECT calendar_date + INTERVAL 1 DAY
    FROM DateSeries
    WHERE calendar_date < '2026-01-10'
)
SELECT CAST(calendar_date AS DATE) AS calendar_date 
FROM DateSeries;

```

---

-- ## 💡 Practical Business Use Case: Finding "Gaps" in Data

-- The absolute number-one reason data analysts generate a date series is to handle **missing data** in reporting.

-- If you try to count daily sales using `GROUP BY sale_date`, any day with zero sales will be completely missing from your results. By generating a master list of sequential dates and `LEFT JOIN`ing your transactional data to it, those empty days will elegantly display as `0` instead of vanishing completely.

-- ```sql
-- -- Example concept pattern
SELECT 
    ds.calendar_date, 
    COALESCE(COUNT(s.order_id), 0) AS total_orders
FROM (
    -- Imagine this subquery generates our continuous 30-day series
    SELECT * FROM master_date_series 
) ds
LEFT JOIN sales s ON ds.calendar_date = s.sale_date
GROUP BY ds.calendar_date;

