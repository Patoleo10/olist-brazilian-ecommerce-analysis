-- Olist Brazilian E-Commerce Analysis
-- 02: Customer Analysis
-- Database: olist_analysis

USE olist_analysis;


-- 1. Count unique customers

SELECT
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM raw_olist_customers_dataset;


-- 2. Identify the number of orders per customer

SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS total_orders
FROM raw_olist_customers_dataset AS c
JOIN raw_olist_orders_dataset AS o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id;


-- 3. Identify repeat customers

SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS total_orders
FROM raw_olist_customers_dataset AS c
JOIN raw_olist_orders_dataset AS o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(o.order_id) > 1;


-- 4. Compare one-time and repeat customer spending

WITH order_payments AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_value
    FROM raw_olist_order_payments_dataset
    GROUP BY order_id
),

customer_spending AS (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders,
        ROUND(SUM(p.order_value), 2) AS total_spending
    FROM raw_olist_orders_dataset AS o
    JOIN order_payments AS p
        ON o.order_id = p.order_id
    JOIN raw_olist_customers_dataset AS c
        ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time customers'
        ELSE 'Repeat customers'
    END AS customer_group,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_spending), 2) AS total_spending,
    ROUND(AVG(total_spending), 2) AS average_spending
FROM customer_spending
GROUP BY customer_group;
