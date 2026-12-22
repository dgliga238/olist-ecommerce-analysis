SELECT COUNT(*) AS orders,
       ROUND(AVG(delivery_days), 1) AS avg_days,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delivery_days) AS median_days,
       MIN(delivery_days) AS min_days,
       MAX(delivery_days) AS max_days
FROM orders_clean
WHERE delivery_days IS NOT NULL;

SELECT c.customer_state,
       COUNT(*) AS orders,
       ROUND(AVG(o.delivery_days), 1) AS avg_days,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY o.delivery_days) AS median_days
FROM orders_clean AS o
JOIN customers   AS c ON o.customer_id = c.customer_id
WHERE o.delivery_days IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 100
ORDER BY median_days DESC, avg_days DESC;