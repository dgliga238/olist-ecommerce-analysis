SELECT * FROM orders_clean;
SELECT * FROM order_items;

WITH monthly as(
	SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS purchase_month,COUNT (DISTINCT orders_clean.order_id) AS orders, SUM(price + freight_value) AS revenue 
	FROM orders_clean
	JOIN order_items ON orders_clean.order_id=order_items.order_id
	GROUP BY purchase_month
)
SELECT purchase_month,
       revenue,
       LAG(revenue) OVER (ORDER BY purchase_month) AS prev_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY purchase_month))
             / LAG(revenue) OVER (ORDER BY purchase_month), 1) AS growth_pct
FROM monthly
ORDER BY purchase_month;