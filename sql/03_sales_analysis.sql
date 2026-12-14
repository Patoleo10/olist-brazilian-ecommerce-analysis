
-- Olist Brazilian E-Commerce Analysis
-- 03: Sales Analysis
-- Database: olist_analysis

USE olist_analysis;


-- 1. Overall sales performance

WITH order_payments AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_value
    FROM raw_olist_order_payments_dataset
    GROUP BY order_id
)

SELECT
    COUNT(*) AS total_orders,
    ROUND(SUM(order_value), 2) AS total_revenue,
    ROUND(AVG(order_value), 2) AS average_order_value
FROM order_payments;


-- 2. Monthly revenue, order count and average order value

WITH order_payments AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_value
    FROM raw_olist_order_payments_dataset
    GROUP BY order_id
),

monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS year_month,
        COUNT(*) AS total_orders,
        SUM(p.order_value) AS revenue
    FROM raw_olist_orders_dataset AS o
    JOIN order_payments AS p
        ON o.order_id = p.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)

SELECT
    year_month,
    total_orders,
    ROUND(revenue, 2) AS revenue,
    ROUND(revenue / total_orders, 2) AS average_order_value
FROM monthly_sales
ORDER BY year_month;


-- 3. Sales trend from January 2017 to August 2018

WITH order_payments AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_value
    FROM raw_olist_order_payments_dataset
    GROUP BY order_id
),

monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS year_month,
        COUNT(*) AS total_orders,
        SUM(p.order_value) AS revenue
    FROM raw_olist_orders_dataset AS o
    JOIN order_payments AS p
        ON o.order_id = p.order_id
    WHERE o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp < '2018-09-01'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)

SELECT
    year_month,
    total_orders,
    ROUND(revenue, 2) AS revenue,
    ROUND(revenue / total_orders, 2) AS average_order_value
FROM monthly_sales
ORDER BY year_month;


-- 4. Compare October and November 2017

WITH order_payments AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_value
    FROM raw_olist_order_payments_dataset
    GROUP BY order_id
),

monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS year_month,
        COUNT(*) AS total_orders,
        SUM(p.order_value) AS revenue
    FROM raw_olist_orders_dataset AS o
    JOIN order_payments AS p
        ON o.order_id = p.order_id
    WHERE o.order_purchase_timestamp >= '2017-10-01'
      AND o.order_purchase_timestamp < '2017-12-01'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)

SELECT
    year_month,
    total_orders,
    ROUND(revenue / total_orders, 2) AS average_order_value,
    ROUND(revenue, 2) AS revenue
FROM monthly_sales
ORDER BY year_month;

