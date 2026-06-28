Customer Lifetime Value (CLV)
Problem Statement: Measure the long-term monetary value of each customer. Calculate total revenue generated, total number of purchases, active lifespan (days between first and last purchase), and average order value per user.

The Code:

SQL
SELECT 
    user_id,
    COUNT(order_id) AS Total_Orders,
    DATEDIFF(day, MIN(order_date), MAX(order_date)) AS Lifespan_Days,
    SUM(order_amount) AS Lifetime_Value,
    SUM(order_amount) / NULLIF(COUNT(order_id), 0) AS Average_Order_Value
FROM orders
GROUP BY user_id
ORDER BY Lifetime_Value DESC;
Explanation: This query rolls up all transaction history by user_id. MIN(order_date) and MAX(order_date) capture their active lifespan. The NULLIF function protects against division-by-zero errors by converting a count of 0 to a NULL value, which safely returns a NULL result instead of failing.