Revenue Growth (Month-over-Month Growth)
Problem Statement: Calculate the total business sales revenue for each month, and display it side-by-side with the previous month's revenue to calculate the MoM growth percentage.

The Code:

SQL
WITH MonthlyRevenue AS (
    SELECT 
        FORMAT(order_date, 'yyyy-MM') AS YearMonth,
        SUM(order_amount) AS Current_Month_Revenue
    FROM orders
    GROUP BY FORMAT(order_date, 'yyyy-MM')
)
SELECT 
    YearMonth,
    Current_Month_Revenue,
    LAG(Current_Month_Revenue) OVER (ORDER BY YearMonth) AS Previous_Month_Revenue,
    ((Current_Month_Revenue - LAG(Current_Month_Revenue) OVER (ORDER BY YearMonth)) * 100.0) / 
        LAG(Current_Month_Revenue) OVER (ORDER BY YearMonth) AS MoM_Growth_Pct
FROM MonthlyRevenue;
Explanation: We use the window function LAG() to pull data from a prior row without needing a self-join. This allows us to compare the current month's revenue against the previous month's revenue and calculate the growth rate.