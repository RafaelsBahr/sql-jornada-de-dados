-- Report 4: customers split into 5 revenue groups (group 1 = highest revenue)
WITH revenue_by_customer AS (
    SELECT c.company_name,
           SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY c.company_name
)
SELECT company_name, revenue,
       NTILE(5) OVER (ORDER BY revenue DESC) AS revenue_group
FROM revenue_by_customer
ORDER BY revenue DESC;
