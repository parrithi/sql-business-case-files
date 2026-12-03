-- Establish the denominator and count distinct active customers per month.
WITH cohort AS (
    SELECT user_id,
           DATE_TRUNC('month', MIN(transaction_date))::DATE AS cohort_month
    FROM transactions
    GROUP BY user_id
),
cohort_users AS (
    SELECT cohort_month, COUNT(*) AS cohort_users
    FROM cohort
    GROUP BY cohort_month
),
activity AS (
    SELECT t.user_id, c.cohort_month,
           DATE_TRUNC('month', t.transaction_date)::DATE AS activity_month
    FROM transactions t
    JOIN cohort c ON t.user_id = c.user_id
)
SELECT a.cohort_month, a.activity_month, s.cohort_users,
       COUNT(DISTINCT a.user_id) AS active_users
FROM activity a
JOIN cohort_users s ON a.cohort_month = s.cohort_month
GROUP BY a.cohort_month, a.activity_month, s.cohort_users
ORDER BY a.cohort_month, a.activity_month;
