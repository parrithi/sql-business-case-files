-- Count independent stage populations.
WITH user_stats AS (
    SELECT u.user_id, COUNT(e.event_id) AS event_count,
           COUNT(e.event_id) FILTER (WHERE e.event_type = 'purchase') AS purchase_count
    FROM users u LEFT JOIN events e ON u.user_id = e.user_id
    GROUP BY u.user_id
)
SELECT COUNT(*) AS signup_users,
       COUNT(*) FILTER (WHERE event_count >= 1) AS activated_users,
       COUNT(*) FILTER (WHERE event_count >= 5) AS engaged_users,
       COUNT(*) FILTER (WHERE purchase_count >= 1) AS converted_users
FROM user_stats;
