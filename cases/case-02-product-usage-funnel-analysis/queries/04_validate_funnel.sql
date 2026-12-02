-- Check population overlap rather than assuming sequential progression.
WITH user_stats AS (
    SELECT u.user_id, COUNT(e.event_id) AS event_count,
           COUNT(e.event_id) FILTER (WHERE e.event_type = 'purchase') AS purchase_count
    FROM users u LEFT JOIN events e ON u.user_id = e.user_id
    GROUP BY u.user_id
)
SELECT COUNT(*) FILTER (WHERE event_count >= 5) AS engaged_users,
       COUNT(*) FILTER (WHERE event_count >= 5 AND purchase_count >= 1) AS engaged_and_converted,
       COUNT(*) FILTER (WHERE event_count < 5 AND purchase_count >= 1) AS converted_without_engagement,
       ROUND(COUNT(*) FILTER (WHERE event_count >= 5 AND purchase_count >= 1) * 100.0 /
             NULLIF(COUNT(*) FILTER (WHERE event_count >= 5), 0), 2) AS engaged_user_purchase_rate
FROM user_stats;
