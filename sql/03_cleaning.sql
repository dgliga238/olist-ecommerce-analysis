
-- orders_clean
CREATE OR REPLACE VIEW orders_clean AS
SELECT o.*,
       o.order_delivered_customer_date::date - o.order_purchase_timestamp::date      AS delivery_days,
       o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date AS is_late
FROM orders AS o
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';


-- products_clean
CREATE OR REPLACE VIEW products_clean AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english,
                p.product_category_name,
                'unknown') AS category
FROM products AS p
LEFT JOIN category_translation AS t
       ON p.product_category_name = t.product_category_name;


-- reviews_clean
CREATE OR REPLACE VIEW reviews_clean AS
WITH numbered AS (
    SELECT r.*,
           ROW_NUMBER() OVER (
               PARTITION BY r.order_id
               ORDER BY r.review_answer_timestamp DESC, r.review_id
           ) AS rn
    FROM order_reviews AS r
)
SELECT order_id, review_id, review_score,
       review_creation_date, review_answer_timestamp
FROM numbered
WHERE rn = 1;


-- Check
SELECT COUNT(*) AS orders_in_analysis FROM orders_clean;      
SELECT COUNT(*) AS products FROM products_clean;               
SELECT COUNT(*) AS reviews, COUNT(DISTINCT order_id) AS orders
FROM reviews_clean;                                           
