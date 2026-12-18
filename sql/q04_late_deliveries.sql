SELECT COUNT(*) AS orders,
       COUNT(*) FILTER (WHERE is_late) AS late_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_late) / COUNT(*), 2) AS late_pct
FROM orders_clean
WHERE is_late IS NOT NULL;

SELECT c.customer_state,
       COUNT(*) AS orders,
       COUNT(*) FILTER (WHERE o.is_late) AS late_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE o.is_late) / COUNT(*), 2) AS late_pct
FROM orders_clean AS o
JOIN customers   AS c ON o.customer_id = c.customer_id
WHERE o.is_late IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 100
ORDER BY late_pct DESC;