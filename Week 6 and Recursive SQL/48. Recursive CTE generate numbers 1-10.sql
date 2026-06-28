WITH NumberGen AS (
    -- Anchor
    SELECT 1 AS n
    UNION ALL
    -- Recursive step
    SELECT n + 1
    FROM NumberGen
    WHERE n < 10
)
SELECT n FROM NumberGen;