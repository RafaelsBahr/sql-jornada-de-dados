-- Report 7: UK customers with total revenue above 1000, saved as a view
CREATE OR REPLACE VIEW uk_customers_over_1000 AS
SELECT c.company_name,
       SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_details od ON od.order_id = o.order_id
WHERE c.country = 'UK'
GROUP BY c.company_name
HAVING SUM(od.unit_price * od.quantity * (1 - od.discount)) > 1000;

SELECT * FROM uk_customers_over_1000 ORDER BY revenue DESC;
