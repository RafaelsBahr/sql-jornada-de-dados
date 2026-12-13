-- Report 1: total revenue in 1997 (with discount)
SELECT SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue_1997
FROM order_details od
JOIN orders o ON o.order_id = od.order_id
WHERE EXTRACT(YEAR FROM o.order_date) = 1997;
