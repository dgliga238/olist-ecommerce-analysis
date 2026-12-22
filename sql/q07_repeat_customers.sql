SELECT * FROM orders_clean;

WITH ct AS
(SELECT customer_unique_id ,
	COUNT(DISTINCT order_id) AS orders
FROM orders_clean
JOIN customers ON orders_clean.customer_id = customers.customer_id
GROUP BY customer_unique_id
)
SELECT COUNT(*) AS all_customers,
	COUNT(*) FILTER (WHERE orders >= 2) AS repeated_customers,
	ROUND(100.0 * (COUNT(*) FILTER (WHERE orders >= 2))/COUNT(*), 2) AS repeat_percent
FROM ct;
