Day 21: Recursive Cumulative Calculations
Goal: Create a running total sequence day-by-day using recursion (highly asked architectural alternative to SUM() OVER ()).

SQL
WITH OrderedSales AS (
    -- Assign deterministic indexes to order dates sequentially 
    SELECT sales_date, amount,
           ROW_NUMBER() OVER (ORDER BY sales_date) AS rn
    FROM daily_sales
),
RunningTotal AS (
    -- Anchor: Row 1 initial value
    SELECT rn, sales_date, amount, amount AS cumulative_sum
    FROM OrderedSales
    WHERE rn = 1
    
    UNION ALL
    
    -- Recursive Step: Add previous day sum to current day amount
    SELECT os.rn, os.sales_date, os.amount, 
           rt.cumulative_sum + os.amount
    FROM OrderedSales os
    JOIN RunningTotal rt ON os.rn = rt.rn + 1
)
SELECT sales_date, amount, cumulative_sum FROM RunningTotal;