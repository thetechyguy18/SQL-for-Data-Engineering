WITH Calendar AS (
    -- Anchor: Start Date
    SELECT CAST('2026-06-01' AS DATE) AS calendar_date
    UNION ALL
    -- Recursive step: Increment day
    SELECT DATEADD(day, 1, calendar_date)
    FROM Calendar
    WHERE calendar_date < CAST('2026-06-07' AS DATE)
)
SELECT calendar_date FROM Calendar;