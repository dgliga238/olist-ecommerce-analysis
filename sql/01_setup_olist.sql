-- =====================================================================
-- Project 1: Olist e-commerce analysis  -  PostgreSQL setup
-- Creates the 9 Olist tables, loads the Kaggle CSVs, adds keys, and
-- prints row counts so you can check the load.
--
-- HOW TO RUN (psql / "SQL Shell (psql)" on Windows):
--   1. createdb olist            (or in pgAdmin: right-click Databases > Create)
--   2. In a terminal, cd into the folder that holds the 9 CSV files
--   3. psql -U postgres -d olist -f path\to\01_setup_olist.sql
-- \copy reads files relative to the folder psql was started from.
-- pgAdmin's Query Tool does NOT support \copy: use psql for this file.
-- =====================================================================

SET client_encoding = 'UTF8';


DROP TABLE IF EXISTS order_reviews, order_payments, order_items, orders,
  customers, products, sellers, geolocation, category_translation CASCADE;

CREATE TABLE customers (
  customer_id              TEXT PRIMARY KEY,  -- one id PER ORDER
  customer_unique_id       TEXT NOT NULL,     -- the real person (use for repeat-customer analysis)
  customer_zip_code_prefix TEXT,              -- text, not int: keeps leading zeros
  customer_city            TEXT,
  customer_state           CHAR(2)
);

CREATE TABLE sellers (
  seller_id              TEXT PRIMARY KEY,
  seller_zip_code_prefix TEXT,
  seller_city            TEXT,
  seller_state           CHAR(2)
);

CREATE TABLE products (
  product_id                 TEXT PRIMARY KEY,
  product_category_name      TEXT,
  product_name_lenght        INT,   -- misspelling is in the original data
  product_description_lenght INT,
  product_photos_qty         INT,
  product_weight_g           INT,
  product_length_cm          INT,
  product_height_cm          INT,
  product_width_cm           INT
);

CREATE TABLE category_translation (
  product_category_name         TEXT PRIMARY KEY,
  product_category_name_english TEXT
);

CREATE TABLE geolocation (            -- no key: many rows per zip prefix
  geolocation_zip_code_prefix TEXT,
  geolocation_lat             NUMERIC,
  geolocation_lng             NUMERIC,
  geolocation_city            TEXT,
  geolocation_state           CHAR(2)
);

CREATE TABLE orders (
  order_id                      TEXT PRIMARY KEY,
  customer_id                   TEXT NOT NULL,
  order_status                  TEXT,
  order_purchase_timestamp      TIMESTAMP,
  order_approved_at             TIMESTAMP,
  order_delivered_carrier_date  TIMESTAMP,
  order_delivered_customer_date TIMESTAMP,
  order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
  order_id            TEXT,
  order_item_id       INT,          -- 1, 2, 3... position inside the order
  product_id          TEXT,
  seller_id           TEXT,
  shipping_limit_date TIMESTAMP,
  price               NUMERIC(10,2),
  freight_value       NUMERIC(10,2),
  PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
  order_id             TEXT,
  payment_sequential   INT,
  payment_type         TEXT,
  payment_installments INT,
  payment_value        NUMERIC(10,2),
  PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (          -- no PK on purpose: review_id is NOT unique in this data
  review_id               TEXT,
  order_id                TEXT,
  review_score            INT,
  review_comment_title    TEXT,
  review_comment_message  TEXT,
  review_creation_date    TIMESTAMP,
  review_answer_timestamp TIMESTAMP
);

\echo 'Loading CSVs (geolocation has ~1M rows, give it a moment)...'
\copy customers            FROM 'olist_customers_dataset.csv'           WITH (FORMAT csv, HEADER true)
\copy sellers              FROM 'olist_sellers_dataset.csv'             WITH (FORMAT csv, HEADER true)
\copy products             FROM 'olist_products_dataset.csv'            WITH (FORMAT csv, HEADER true)
\copy category_translation FROM 'product_category_name_translation.csv' WITH (FORMAT csv, HEADER true)
\copy geolocation          FROM 'olist_geolocation_dataset.csv'         WITH (FORMAT csv, HEADER true)
\copy orders               FROM 'olist_orders_dataset.csv'              WITH (FORMAT csv, HEADER true)
\copy order_items          FROM 'olist_order_items_dataset.csv'         WITH (FORMAT csv, HEADER true)
\copy order_payments       FROM 'olist_order_payments_dataset.csv'      WITH (FORMAT csv, HEADER true)
\copy order_reviews        FROM 'olist_order_reviews_dataset.csv'       WITH (FORMAT csv, HEADER true)

-- Foreign keys are added AFTER loading. If one fails, don't delete rows to
-- make it pass: tell me the error, it's a data-quality finding.
ALTER TABLE orders      ADD FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE order_items ADD FOREIGN KEY (order_id)    REFERENCES orders(order_id);
ALTER TABLE order_items ADD FOREIGN KEY (product_id)  REFERENCES products(product_id);
ALTER TABLE order_items ADD FOREIGN KEY (seller_id)   REFERENCES sellers(seller_id);
ALTER TABLE order_payments ADD FOREIGN KEY (order_id) REFERENCES orders(order_id);
ALTER TABLE order_reviews  ADD FOREIGN KEY (order_id) REFERENCES orders(order_id);

\echo 'Row counts:'
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;
