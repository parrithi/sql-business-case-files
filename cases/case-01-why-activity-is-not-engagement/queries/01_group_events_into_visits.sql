-- STEP 1: Turn a flat list of clicks into real visits ("sessions").
-- Business rule: a new visit starts after more than 30 minutes of silence.
-- Result is saved as a view so the next steps can reuse it.

CREATE OR REPLACE VIEW sessionized_events AS
WITH gaps AS (
    -- For every event, look back at the same user's previous event.
    SELECT
        event_id,
        user_id,
        event_type,
        event_timestamp,
        LAG(event_timestamp) OVER (
            PARTITION BY user_id
            ORDER BY event_timestamp, event_id      -- event_id breaks timestamp ties
        ) AS previous_event_time
    FROM events
),
flagged AS (
    -- Mark 1 when an event opens a new visit, otherwise 0.
    SELECT
        *,
        CASE
            WHEN previous_event_time IS NULL                                   -- user's first ever event
              OR event_timestamp - previous_event_time > INTERVAL '30 minutes' -- strictly more than 30
            THEN 1 ELSE 0
        END AS starts_new_visit
    FROM gaps
)
-- A running total of the 1s gives every event its visit number.
SELECT
    *,
    SUM(starts_new_visit) OVER (
        PARTITION BY user_id
        ORDER BY event_timestamp, event_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS session_id
FROM flagged;
