-- STEP 2: One row per visit: who, which visit, when it began/ended, how many actions.
-- This is the exact output format of the original practice problem.

SELECT
    user_id,
    session_id,
    TO_CHAR(MIN(event_timestamp), 'YYYY-MM-DD HH24:MI:SS') AS session_start,
    TO_CHAR(MAX(event_timestamp), 'YYYY-MM-DD HH24:MI:SS') AS session_end,
    COUNT(*)                                               AS event_count
FROM sessionized_events
GROUP BY user_id, session_id
ORDER BY user_id, session_id;
