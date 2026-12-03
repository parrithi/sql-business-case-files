-- Business extension: include zero-activity months, exclude unobserved future months.
-- Change the explicit observation cutoff only when complete data is available.
WITH params AS (
    SELECT DATE '2024-03-31' AS observed_through
),
eligible AS (
    SELECT t.* FROM transactions t CROSS JOIN params p
    WHERE t.transaction_date <= p.observed_through
),
cohort AS (
    SELECT user_id, DATE_TRUNC('month', MIN(transaction_date))::DATE AS cohort_month
    FROM eligible GROUP BY user_id
),
sizes AS (
    SELECT cohort_month, COUNT(*) AS cohort_size FROM cohort GROUP BY cohort_month
),
activity AS (
    SELECT c.cohort_month, DATE_TRUNC('month', e.transaction_date)::DATE AS activity_month,
           COUNT(DISTINCT e.user_id) AS active_users
    FROM eligible e JOIN cohort c ON c.user_id = e.user_id
    GROUP BY c.cohort_month, DATE_TRUNC('month', e.transaction_date)::DATE
),
calendar AS (
    SELECT s.cohort_month, s.cohort_size, g.month_start::DATE AS activity_month
    FROM sizes s CROSS JOIN params p
    CROSS JOIN LATERAL GENERATE_SERIES(
        s.cohort_month::TIMESTAMP,
        DATE_TRUNC('month', (p.observed_through + 1)::TIMESTAMP) - INTERVAL '1 month',
        INTERVAL '1 month'
    ) AS g(month_start)
)
SELECT TO_CHAR(c.cohort_month, 'YYYY-MM') AS cohort_month,
       ((EXTRACT(YEAR FROM c.activity_month) - EXTRACT(YEAR FROM c.cohort_month)) * 12
        + EXTRACT(MONTH FROM c.activity_month) - EXTRACT(MONTH FROM c.cohort_month))::INT AS month_number,
       c.cohort_size,
       COALESCE(a.active_users, 0) AS active_users,
       ROUND(COALESCE(a.active_users, 0) * 100.0 / NULLIF(c.cohort_size, 0), 2) AS retention_rate
FROM calendar c LEFT JOIN activity a
  ON c.cohort_month = a.cohort_month AND c.activity_month = a.activity_month
ORDER BY c.cohort_month, c.activity_month;
