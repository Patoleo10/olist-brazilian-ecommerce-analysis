
-- Olist Brazilian E-Commerce Analysis
-- 04: Product and Category Analysis
-- Database: olist_analysis

USE olist_analysis;


-- 1. Compare category performance in October and November 2017
-- Revenue is based on product price and excludes freight.

WITH monthly_category AS (
    SELECT
        p.product_category_name AS category,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS year_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS revenue
    FROM raw_olist_orders_dataset AS o
    JOIN raw_olist_order_items_dataset AS oi
        ON o.order_id = oi.order_id
    JOIN raw_olist_products_dataset AS p
        ON oi.product_id = p.product_id
    WHERE o.order_purchase_timestamp >= '2017-10-01'
      AND o.order_purchase_timestamp < '2017-12-01'
    GROUP BY
        p.product_category_name,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),

category_comparison AS (
    SELECT
        category,
        SUM(CASE WHEN year_month = '2017-10'
            THEN total_orders ELSE 0 END) AS october_orders,
        SUM(CASE WHEN year_month = '2017-11'
            THEN total_orders ELSE 0 END) AS november_orders,
        SUM(CASE WHEN year_month = '2017-10'
            THEN revenue ELSE 0 END) AS october_revenue,
        SUM(CASE WHEN year_month = '2017-11'
            THEN revenue ELSE 0 END) AS november_revenue
    FROM monthly_category
    GROUP BY category
)

SELECT
    category,
    october_orders,
    november_orders,
    november_orders - october_orders AS order_change,
    ROUND(october_revenue, 2) AS october_revenue,
    ROUND(november_revenue, 2) AS november_revenue,
    ROUND(november_revenue - october_revenue, 2) AS revenue_change,
    ROUND(
        (november_revenue - october_revenue)
        / NULLIF(october_revenue, 0) * 100, 2
    ) AS revenue_growth_pct
FROM category_comparison
ORDER BY revenue_change DESC;


-- 2. Investigate ferramentas_jardim category performance

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS year_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
    ) AS revenue_per_order,
    COUNT(DISTINCT oi.product_id) AS distinct_products,
    COUNT(*) AS order_item_records
FROM raw_olist_orders_dataset AS o
JOIN raw_olist_order_items_dataset AS oi
    ON o.order_id = oi.order_id
JOIN raw_olist_products_dataset AS p
    ON oi.product_id = p.product_id
WHERE p.product_category_name = 'ferramentas_jardim'
  AND o.order_purchase_timestamp >= '2017-10-01'
  AND o.order_purchase_timestamp < '2017-12-01'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY year_month;


-- 3. Compare individual products within ferramentas_jardim
-- Count(*) represents order-item records, not units sold.

WITH product_monthly AS (
    SELECT
        oi.product_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS year_month,
        COUNT(*) AS item_records,
        ROUND(AVG(oi.price), 2) AS average_price,
        ROUND(SUM(oi.price), 2) AS revenue
    FROM raw_olist_orders_dataset AS o
    JOIN raw_olist_order_items_dataset AS oi
        ON o.order_id = oi.order_id
    JOIN raw_olist_products_dataset AS p
        ON oi.product_id = p.product_id
    WHERE p.product_category_name = 'ferramentas_jardim'
      AND o.order_purchase_timestamp >= '2017-10-01'
      AND o.order_purchase_timestamp < '2017-12-01'
    GROUP BY
        oi.product_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),

product_comparison AS (
    SELECT
        product_id,
        SUM(CASE WHEN year_month = '2017-10'
            THEN item_records ELSE 0 END) AS october_records,
        SUM(CASE WHEN year_month = '2017-11'
            THEN item_records ELSE 0 END) AS november_records,
        MAX(CASE WHEN year_month = '2017-10'
            THEN average_price END) AS october_avg_price,
        MAX(CASE WHEN year_month = '2017-11'
            THEN average_price END) AS november_avg_price,
        SUM(CASE WHEN year_month = '2017-10'
            THEN revenue ELSE 0 END) AS october_revenue,
        SUM(CASE WHEN year_month = '2017-11'
            THEN revenue ELSE 0 END) AS november_revenue
    FROM product_monthly
    GROUP BY product_id
)

SELECT
    product_id,
    october_records,
    november_records,
    november_records - october_records AS record_change,
    october_avg_price,
    november_avg_price,
    ROUND(october_revenue, 2) AS october_revenue,
    ROUND(november_revenue, 2) AS november_revenue
FROM product_comparison
ORDER BY record_change DESC
LIMIT 10;

