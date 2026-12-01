-- STEP 3: Do short "one-touch" visits behave differently from longer ones?

WITH visit_facts AS (
    SELECT
        user_id,
        session_id,
        COUNT(*)                                    AS event_count,
        MAX(event_timestamp) - MIN(event_timestamp) AS visit_length,
        BOOL_OR(event_type = 'purchase')            AS bought
    FROM sessionized_events
    GROUP BY user_id, session_id
)
SELECT
    CASE WHEN event_count = 1 THEN 'One-touch visit' ELSE 'Multi-touch visit' END AS visit_type,
    COUNT(*)                                                    AS visits,
    SUM(CASE WHEN bought THEN 1 ELSE 0 END)                     AS purchases,
    ROUND(100.0 * SUM(CASE WHEN bought THEN 1 ELSE 0 END) / COUNT(*), 1) AS purchase_rate_pct
FROM visit_facts
GROUP BY 1
ORDER BY 1;
