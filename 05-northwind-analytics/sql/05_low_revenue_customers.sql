-- Report 5: customers in revenue groups 3, 4 and 5 (marketing campaign target)
WITH revenue_by_customer AS (
    SELECT c.company_name,
           SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY c.company_name
),
customer_groups AS (
    SELECT company_name, revenue,
           NTILE(5) OVER (ORDER BY revenue DESC) AS revenue_group
    FROM revenue_by_customer
)
SELECT company_name, revenue, revenue_group
FROM customer_groups
WHERE revenue_group > 2
ORDER BY revenue DESC;
