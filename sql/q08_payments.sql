WITH by_type AS (
    SELECT p.payment_type,
           COUNT(DISTINCT p.order_id)     AS orders,
           ROUND(AVG(p.payment_value), 2) AS avg_payment
    FROM order_payments AS p
    JOIN orders_clean   AS o ON p.order_id = o.order_id
    GROUP BY p.payment_type
),
total AS (
    SELECT COUNT(DISTINCT o.order_id) AS all_orders
    FROM orders_clean AS o
)
SELECT b.payment_type,
       b.orders,
       ROUND(100.0 * b.orders / t.all_orders, 2) AS share_pct,
       b.avg_payment
FROM by_type AS b
CROSS JOIN total AS t
ORDER BY b.orders DESC;


SELECT p.payment_installments,
       COUNT(DISTINCT p.order_id) AS orders
FROM order_payments AS p
JOIN orders_clean   AS o ON p.order_id = o.order_id
WHERE p.payment_type = 'credit_card'
GROUP BY p.payment_installments
ORDER BY p.payment_installments;