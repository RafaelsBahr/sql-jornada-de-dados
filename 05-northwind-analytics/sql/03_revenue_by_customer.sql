-- Report 3: total revenue by customer
SELECT c.company_name,
       SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_details od ON od.order_id = o.order_id
GROUP BY c.company_name
ORDER BY revenue DESC;
