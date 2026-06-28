Product Popularity Ranking (Top Selling Products)
Problem Statement: Within each inventory category, rank all items based on total revenue generated. Filter the results to display only the top-selling product for each category.

The Code:

SQL
WITH RankedInventory AS (
    SELECT 
        p.category,
        p.product_name,
        SUM(o.order_amount) AS Total_Revenue,
        DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(o.order_amount) DESC) AS Item_Rank
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    GROUP BY p.category, p.product_name
)
SELECT category, product_name, Total_Revenue
FROM RankedInventory
WHERE Item_Rank = 1;
Explanation: We aggregate total order value by product name and apply DENSE_RANK(). The PARTITION BY p.category clause ensures that the ranking ranks items within their respective category rather than across the entire catalog. Wrapping this inside a CTE allows us to filter for Item_Rank = 1