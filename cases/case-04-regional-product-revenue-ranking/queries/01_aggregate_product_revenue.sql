-- One row per region/product; aggregate BEFORE ranking.
WITH total_revenue AS (
    SELECT region, product_name, SUM(revenue) AS total_revenue
    FROM sales
    GROUP BY region, product_name
)
SELECT region, product_name, total_revenue
FROM total_revenue ORDER BY region, total_revenue DESC, product_name;
