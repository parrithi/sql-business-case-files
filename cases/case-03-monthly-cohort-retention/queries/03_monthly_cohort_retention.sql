-- Original supplied solution (formatting only).
-- Returns observed cohort/activity combinations, not zero-filled months.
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
SELECT TO_CHAR(a.cohort_month, 'YYYY-MM') AS cohort_month,
       ((EXTRACT(YEAR FROM a.activity_month) - EXTRACT(YEAR FROM a.cohort_month)) * 12
      + EXTRACT(MONTH FROM a.activity_month) - EXTRACT(MONTH FROM a.cohort_month))::INT AS month_number,
       COUNT(DISTINCT a.user_id) AS active_users,
       ROUND(COUNT(DISTINCT a.user_id) * 100.0 / s.cohort_users, 2) AS retention_rate
FROM activity a
JOIN cohort_users s ON a.cohort_month = s.cohort_month
GROUP BY a.cohort_month, a.activity_month, s.cohort_users
ORDER BY cohort_month, month_number;
