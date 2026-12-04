-- Both checks should return zero rows.
-- Independent mathematical check: rank = 1 + number of distinct greater revenue levels.
WITH total_revenue AS (
    SELECT region, product_name, SUM(revenue) AS total_revenue
    FROM sales
    GROUP BY region, product_name
), ranked AS (
    SELECT region, product_name, total_revenue,
           DENSE_RANK() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS region_rank
    FROM total_revenue
)
SELECT r.region, r.product_name, r.region_rank
FROM ranked r
WHERE r.region_rank <> 1 + (
    SELECT COUNT(DISTINCT t.total_revenue)
    FROM total_revenue t
    WHERE t.region = r.region AND t.total_revenue > r.total_revenue
);

-- Check that aggregation did not lose or duplicate source revenue.
WITH total_revenue AS (
    SELECT region, product_name, SUM(revenue) AS total_revenue
    FROM sales
    GROUP BY region, product_name
)
SELECT raw.source_revenue, grouped.aggregated_revenue
FROM (SELECT COALESCE(SUM(revenue), 0) AS source_revenue FROM sales) raw
CROSS JOIN (SELECT COALESCE(SUM(total_revenue), 0) AS aggregated_revenue FROM total_revenue) grouped
WHERE raw.source_revenue <> grouped.aggregated_revenue;
