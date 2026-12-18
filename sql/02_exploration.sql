-- 1. Order statuses: which orders can count as revenue?
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;


-- 2 Data coverage: first and last purchase.
SELECT MIN(order_purchase_timestamp) AS first_purchase,
       MAX(order_purchase_timestamp) AS last_purchase
FROM orders;

-- 3 Orders per month: are any months incomplete?

SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS purchase_month,
       COUNT(*) AS orders
FROM orders
GROUP BY purchase_month
ORDER BY purchase_month;


-- 4 Which id identifies a real customer?
SELECT COUNT(DISTINCT customer_id)        AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;


-- 5 Delivered orders with no delivery date.
SELECT COUNT(*) AS delivered_without_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;


-- 6 City names: same city written several ways?
SELECT COUNT(DISTINCT customer_city)              AS cities_raw,
       COUNT(DISTINCT LOWER(TRIM(customer_city))) AS cities_normalized
FROM customers;

-- 7 List of city names, to look for variants by eye.
SELECT customer_city, COUNT(*) AS customers
FROM customers
GROUP BY customer_city
ORDER BY customer_city;


-- 8 Products with no category.
SELECT COUNT(*) AS products_without_category
FROM products
WHERE product_category_name IS NULL;


-- 9 Categories with no English translation.
SELECT DISTINCT p.product_category_name AS untranslated_categories
FROM products AS p
LEFT JOIN category_translation AS t
       ON p.product_category_name = t.product_category_name
WHERE t.product_category_name_english IS NULL
  AND p.product_category_name IS NOT NULL;


-- 10 Orders with more than one review?
WITH multi_review AS (
    SELECT order_id, COUNT(*) AS number_of_reviews
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
)
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM multi_review;


-- 11 Are seller city names written in different ways?
SELECT COUNT(DISTINCT seller_city)              AS cities_raw,
       COUNT(DISTINCT LOWER(TRIM(seller_city))) AS cities_normalized
FROM sellers;


-- 12 Do item totals match what was paid?
WITH items AS (
    SELECT order_id, SUM(price + freight_value) AS items_total
    FROM order_items
    GROUP BY order_id
),
payments AS (
    SELECT order_id, SUM(payment_value) AS total_paid
    FROM order_payments
    GROUP BY order_id
)
SELECT COUNT(*) AS orders_compared,
       COUNT(*) FILTER (WHERE ABS(i.items_total - p.total_paid) > 1) AS orders_different
FROM items AS i
JOIN payments AS p ON i.order_id = p.order_id;