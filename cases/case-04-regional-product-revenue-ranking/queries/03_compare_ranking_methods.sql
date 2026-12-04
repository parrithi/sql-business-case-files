-- Compare three different interpretations of "top three".
-- Alphabetical product name breaks ROW_NUMBER ties only, never DENSE_RANK ties.
WITH total_revenue AS (
    SELECT region, product_name, SUM(revenue) AS total_revenue
    FROM sales
    GROUP BY region, product_name
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY region ORDER BY total_revenue DESC, product_name) AS rn,
           RANK() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS rnk,
           DENSE_RANK() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS drnk
    FROM total_revenue
)
SELECT region,
       SUM(CASE WHEN rn <= 3 THEN 1 ELSE 0 END) AS row_number_count,
       SUM(CASE WHEN rnk <= 3 THEN 1 ELSE 0 END) AS rank_count,
       SUM(CASE WHEN drnk <= 3 THEN 1 ELSE 0 END) AS dense_rank_count
FROM ranked GROUP BY region ORDER BY region;
