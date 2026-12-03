-- Identify the acquisition month from each user's first observed purchase.
SELECT user_id,
       MIN(transaction_date) AS first_transaction,
       DATE_TRUNC('month', MIN(transaction_date))::DATE AS cohort_month
FROM transactions
GROUP BY user_id
ORDER BY cohort_month, user_id;
