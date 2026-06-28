Cohort Analysis & Monthly Active Users (MAU)
Problem Statement: Establish structural cohorts based on a user's signup month. Track these specific user groups to determine how many distinct individuals remain active in Month 0 (signup month), Month 1 (the following month), and Month 2.

The Code:

SQL
SELECT 
    FORMAT(s.signup_date, 'yyyy-MM') AS Cohort_Month,
    COUNT(DISTINCT a.user_id) AS Total_Unique_Active_Users,
    COUNT(DISTINCT CASE WHEN DATEDIFF(month, s.signup_date, a.activity_date) = 0 THEN a.user_id END) AS Month_0_Active,
    COUNT(DISTINCT CASE WHEN DATEDIFF(month, s.signup_date, a.activity_date) = 1 THEN a.user_id END) AS Month_1_Active,
    COUNT(DISTINCT CASE WHEN DATEDIFF(month, s.signup_date, a.activity_date) = 2 THEN a.user_id END) AS Month_2_Active
FROM user_signups s
LEFT JOIN user_activity a ON s.user_id = a.user_id
GROUP BY FORMAT(s.signup_date, 'yyyy-MM')
ORDER BY Cohort_Month;
Explanation: Cohort metrics measure behavior over time. We calculate the relative lifetime age of an activity row using DATEDIFF(month, signup_date, activity_date). This builds a matrix showing exactly how long cohorts remain engaged after sign-up.