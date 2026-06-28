Rolling 7-Day & 30-Day Sales
Problem Statement: For every order in the ledger, calculate a moving summation tracking total company revenue generated over the trailing 7 days and trailing 30 days relative to that transaction date.

The Code:

SQL
SELECT 
    order_id,
    order_date,
    order_amount,
    SUM(order_amount) OVER (
        ORDER BY order_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS Rolling_7_Day_Sales,
    SUM(order_amount) OVER (
        ORDER BY order_date 
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ) AS Rolling_30_Day_Sales
FROM orders
ORDER BY order_date;
Explanation: This query utilizes the ROWS BETWEEN framing window strategy. Instead of looking at the whole table, it restricts the SUM() calculation to a specific window of rows relative to the current row.