SELECT * FROM order_items;
SELECT * FROM orders_clean;
SELECT * FROM customers;

SELECT customer_state,
	COUNT(DISTINCT oi.order_id) as orders, 
	SUM(price + freight_value) as revenue,
	ROUND(SUM(price + freight_value)/COUNT(DISTINCT oi.order_id), 2) AS aov
FROM order_items oi
JOIN orders_clean oc ON oi.order_id=oc.order_id
JOIN customers c ON c.customer_id = oc.customer_id
GROUP BY customer_state
ORDER BY revenue DESC
;