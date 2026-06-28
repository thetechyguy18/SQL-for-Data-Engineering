-- Customer Retention (New vs. Returning Customers)
-- Problem Statement: For each calendar month, identify how many distinct users were active. Sub-segment this group into New Customers (active in their signup month) vs. Returning Customers (active in a month later than their signup month).

The Code:

SQL
SELECT 
    EOMONTH(a.activity_date) AS Activity_Month,
    COUNT(DISTINCT CASE WHEN EOMONTH(s.signup_date) = EOMONTH(a.activity_date) THEN a.user_id END) AS New_Customers,
    COUNT(DISTINCT CASE WHEN EOMONTH(s.signup_date) < EOMONTH(a.activity_date) THEN a.user_id END) AS Returning_Customers
FROM user_activity a
JOIN user_signups s ON a.user_id = s.user_id
GROUP BY EOMONTH(a.activity_date)
ORDER BY Activity_Month;
Explanation: We join active sessions back to the user's base account metrics. By normalizing timelines via EOMONTH(), we assess user status. If their original signup month equals the current evaluation track, they count as New. If the signup date is older than the current month window, they count as Returning.