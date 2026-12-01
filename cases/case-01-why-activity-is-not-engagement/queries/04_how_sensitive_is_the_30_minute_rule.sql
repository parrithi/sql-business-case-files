-- STEP 4: Stress-test the assumption. How many visits do we count if the
-- "silence" rule were 15, 30, 45 or 60 minutes instead?

WITH thresholds AS (
    SELECT UNNEST(ARRAY[15, 30, 45, 60]) AS minutes
),
gaps AS (
    SELECT
        user_id,
        event_timestamp,
        LAG(event_timestamp) OVER (
            PARTITION BY user_id ORDER BY event_timestamp, event_id
        ) AS previous_event_time
    FROM events
)
SELECT
    t.minutes AS silence_rule_minutes,
    COUNT(*) FILTER (
        WHERE g.previous_event_time IS NULL
           OR g.event_timestamp - g.previous_event_time > MAKE_INTERVAL(mins => t.minutes)
    ) AS visits_counted
FROM gaps g
CROSS JOIN thresholds t
GROUP BY t.minutes
ORDER BY t.minutes;
