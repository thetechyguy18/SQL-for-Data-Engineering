. Churn Calculation & Retention Rate
Problem Statement: Calculate the user drop-off between two specific periods. Specifically, look at users who were active in February 2026 and calculate what percentage of them failed to return (churned) vs. what percentage returned (retention rate) in March 2026.

The Code:

SQL
WITH FebUsers AS (
    SELECT DISTINCT user_id FROM user_activity WHERE activity_date BETWEEN '2026-02-01' AND '2026-02-28'
),
MarchUsers AS (
    SELECT DISTINCT user_id FROM user_activity WHERE activity_date BETWEEN '2026-03-01' AND '2026-03-31'
)
SELECT 
    COUNT(f.user_id) AS Feb_Active_Baseline,
    COUNT(m.user_id) AS Retained_In_March,
    COUNT(f.user_id) - COUNT(m.user_id) AS Churned_Count,
    (COUNT(m.user_id) * 100.0) / COUNT(f.user_id) AS Retention_Rate_Pct,
    ((COUNT(f.user_id) - COUNT(m.user_id)) * 100.0) / COUNT(f.user_id) AS Churn_Rate_Pct
FROM FebUsers f
LEFT JOIN MarchUsers m ON f.user_id = m.user_id;
Explanation: This approach isolates two independent monthly activity periods using CTEs. A LEFT JOIN matches February users to March records. If a user has no records for March, the fields return NULL, signaling they churned.