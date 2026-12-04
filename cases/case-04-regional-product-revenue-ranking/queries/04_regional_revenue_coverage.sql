-- Measure selected product coverage using the full regional revenue denominator.
WITH total_revenue AS (
    SELECT region, product_name, SUM(revenue) AS total_revenue
    FROM sales
    GROUP BY region, product_name
), ranked AS (
    SELECT region, product_name, total_revenue,
           DENSE_RANK() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS region_rank
    FROM total_revenue
)
SELECT region,
       COUNT(*) AS products,
       SUM(CASE WHEN region_rank <= 3 THEN 1 ELSE 0 END) AS selected_products,
       SUM(total_revenue) AS regional_revenue,
       SUM(CASE WHEN region_rank <= 3 THEN total_revenue ELSE 0 END) AS selected_revenue,
       ROUND(100.0 * SUM(CASE WHEN region_rank <= 3 THEN total_revenue ELSE 0 END)
             / NULLIF(SUM(total_revenue), 0), 2) AS revenue_share_pct
FROM ranked GROUP BY region ORDER BY region;
