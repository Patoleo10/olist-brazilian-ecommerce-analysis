
-- Olist Brazilian E-Commerce Analysis
-- 01: Data Exploration
-- Database: olist_analysis

USE olist_analysis;

-- 1. Check the number of records in each table

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM raw_olist_customers_dataset

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM raw_olist_geolocation_dataset

UNION ALL

SELECT 'order_items', COUNT(*)
FROM raw_olist_order_items_dataset

UNION ALL

SELECT 'order_payments', COUNT(*)
FROM raw_olist_order_payments_dataset

UNION ALL

SELECT 'order_reviews', COUNT(*)
FROM raw_olist_order_reviews_dataset

UNION ALL

SELECT 'products', COUNT(*)
FROM raw_olist_products_dataset

UNION ALL

SELECT 'sellers', COUNT(*)
FROM raw_olist_sellers_dataset

UNION ALL

SELECT 'category_translation', COUNT(*)
FROM raw_product_category_name_translation

UNION ALL

SELECT 'orders', COUNT(*)
FROM raw_olist_orders_dataset;


-- 2. Inspect sample records from the main tables

SELECT *
FROM raw_olist_orders_dataset
LIMIT 10;

SELECT *
FROM raw_olist_customers_dataset
LIMIT 10;

SELECT *
FROM raw_olist_order_items_dataset
LIMIT 10;

SELECT *
FROM raw_olist_order_payments_dataset
LIMIT 10;

SELECT *
FROM raw_olist_order_reviews_dataset
LIMIT 10;

SELECT *
FROM raw_olist_products_dataset
LIMIT 10;

-- 3. Inspect the structure of the main tables

DESCRIBE raw_olist_orders_dataset;

DESCRIBE raw_olist_customers_dataset;

DESCRIBE raw_olist_order_items_dataset;

DESCRIBE raw_olist_order_payments_dataset;

DESCRIBE raw_olist_order_reviews_dataset;

DESCRIBE raw_olist_products_dataset;
