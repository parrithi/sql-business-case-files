-- Original challenge solution: independent stage counts and ratios.
WITH user_stats AS (
    SELECT u.user_id, COUNT(e.event_id) AS event_count,
           COUNT(e.event_id) FILTER (WHERE e.event_type = 'purchase') AS purchase_count
    FROM users u LEFT JOIN events e ON u.user_id = e.user_id
    GROUP BY u.user_id
),
funnel AS (
    SELECT 1 AS stage_order, 'signup' AS funnel_stage, COUNT(*) AS users_count FROM user_stats
    UNION ALL
    SELECT 2, 'activate', COUNT(*) FILTER (WHERE event_count >= 1) FROM user_stats
    UNION ALL
    SELECT 3, 'engage', COUNT(*) FILTER (WHERE event_count >= 5) FROM user_stats
    UNION ALL
    SELECT 4, 'convert', COUNT(*) FILTER (WHERE purchase_count >= 1) FROM user_stats
),
prev AS (
    SELECT stage_order, funnel_stage, users_count,
           LAG(users_count) OVER (ORDER BY stage_order) AS previous_stage_users
    FROM funnel
)
SELECT funnel_stage, users_count,
       CASE WHEN stage_order = 1 THEN 0.0
            ELSE ROUND(users_count * 100.0 / NULLIF(previous_stage_users, 0), 2)
       END AS conversion_from_prev,
       ROUND(users_count * 100.0 / NULLIF(MAX(users_count) FILTER (WHERE stage_order = 1) OVER (), 0), 2) AS cumulative_conversion
FROM prev ORDER BY stage_order;
