SELECT * FROM order_items;
SELECT * FROM orders_clean;
SELECT * FROM products_clean;

WITH cat AS (
	SELECT category, SUM(price + freight_value) AS revenue
	FROM order_items
	JOIN orders_clean ON order_items.order_id = orders_clean.order_id
	JOIN products_clean ON order_items.product_id = products_clean.product_id
	GROUP BY category),
ranked AS( 
	SELECT category,
    revenue,
    ROUND(revenue * 100.0 / SUM(revenue) OVER (), 2) AS share_pct,
	RANK() OVER (ORDER BY revenue DESC) AS rnk
	FROM cat)
SELECT *
FROM ranked
WHERE rnk <= 15
ORDER BY rnk;
