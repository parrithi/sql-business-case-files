-- User's original solution, formatted; CTE renamed and final ORDER BY added.
-- Top three DISTINCT revenue levels, including all ties.
WITH total_revenue AS (
    SELECT region, product_name, SUM(revenue) AS total_revenue
    FROM sales
    GROUP BY region, product_name
), ranked AS (
    SELECT region, product_name, total_revenue,
           DENSE_RANK() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS region_rank
    FROM total_revenue
)
SELECT region, product_name, total_revenue, region_rank
FROM ranked
WHERE region_rank <= 3
ORDER BY region, region_rank, product_name;
