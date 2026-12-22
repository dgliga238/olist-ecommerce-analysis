SELECT * FROM orders_clean;
SELECT * FROM reviews_clean;

SELECT is_late,
	COUNT(*) AS orders,
	ROUND(AVG(review_score), 2) AS review_score_avg,
	ROUND(100.0 * COUNT(*) FILTER(WHERE review_score <= 2)/COUNT(*), 2) AS BAD_star_reviews
FROM orders_clean
JOIN reviews_clean ON orders_clean.order_id = reviews_clean.order_id
WHERE is_late IS NOT NULL
GROUP BY is_late;