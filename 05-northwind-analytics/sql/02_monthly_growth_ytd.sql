-- Report 2: monthly revenue, year-to-date (YTD) revenue and month-over-month growth
WITH monthly AS (
    SELECT EXTRACT(YEAR FROM o.order_date)  AS year,
           EXTRACT(MONTH FROM o.order_date) AS month,
           SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY year, month
),
with_previous AS (
    SELECT year, month, revenue,
           SUM(revenue) OVER (PARTITION BY year ORDER BY month) AS revenue_ytd,
           LAG(revenue) OVER (ORDER BY year, month)              AS previous_revenue
    FROM monthly
)
SELECT year, month, revenue, revenue_ytd,
       revenue - previous_revenue                            AS difference,
       (revenue - previous_revenue) / previous_revenue * 100 AS pct_change
FROM with_previous
ORDER BY year, month;
