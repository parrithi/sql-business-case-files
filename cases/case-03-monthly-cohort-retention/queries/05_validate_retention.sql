-- Expected: no violations, and one returning January customer after a skipped month.
-- Distinct user-month grain prevents repeated purchases inflating counts.
WITH user_months AS (
    SELECT DISTINCT user_id, DATE_TRUNC('month', transaction_date)::DATE AS activity_month
    FROM transactions
),
history AS (
    SELECT user_id, activity_month,
           MIN(activity_month) OVER (PARTITION BY user_id) AS cohort_month,
           LAG(activity_month) OVER (PARTITION BY user_id ORDER BY activity_month) AS previous_active_month
    FROM user_months
)
SELECT user_id, cohort_month, previous_active_month, activity_month
FROM history
WHERE activity_month > previous_active_month + INTERVAL '1 month'
ORDER BY user_id, activity_month;

-- Check month-zero membership against cohort size and bound active counts.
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
),
counts AS (
    SELECT cohort_month, activity_month, COUNT(DISTINCT user_id) AS active_users
    FROM activity GROUP BY cohort_month, activity_month
)
SELECT c.*, s.cohort_users
FROM counts c JOIN cohort_users s USING (cohort_month)
WHERE c.active_users > s.cohort_users
   OR c.activity_month < c.cohort_month
   OR (c.activity_month = c.cohort_month AND c.active_users <> s.cohort_users);
