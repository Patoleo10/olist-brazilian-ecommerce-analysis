
-- Olist Brazilian E-Commerce Analysis
-- 05: Delivery Analysis
-- Database: olist_analysis

USE olist_analysis;


-- 1. Calculate overall delivery duration

WITH actual_delivery AS (
    SELECT
        order_id,
        TIMESTAMPDIFF(
            DAY,
            order_purchase_timestamp,
            order_delivered_customer_date
        ) AS delivery_days
    FROM raw_olist_orders_dataset
    WHERE order_delivered_customer_date <> ''
)

SELECT
    COUNT(*) AS eligible_orders,
    ROUND(AVG(delivery_days), 2) AS average_delivery_days,
    MIN(delivery_days) AS minimum_delivery_days,
    MAX(delivery_days) AS maximum_delivery_days
FROM actual_delivery;


-- 2. Calculate median delivery duration

WITH actual_delivery AS (
    SELECT
        TIMESTAMPDIFF(
            DAY,
            order_purchase_timestamp,
            order_delivered_customer_date
        ) AS delivery_days
    FROM raw_olist_orders_dataset
    WHERE order_delivered_customer_date <> ''
),

ranked_delivery AS (
    SELECT
        delivery_days,
        ROW_NUMBER() OVER (ORDER BY delivery_days) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM actual_delivery
)

SELECT
    ROUND(AVG(delivery_days), 2) AS median_delivery_days
FROM ranked_delivery
WHERE row_num IN (
    FLOOR(total_rows / 2),
    FLOOR((total_rows + 1) / 2))
);


-- 3. Calculate overall on-time delivery performance

SELECT
    CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 'On_time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS percentage
FROM raw_olist_orders_dataset
WHERE order_delivered_customer_date <> ''
  AND order_estimated_delivery_date <> ''
GROUP BY delivery_status;


-- 4. Compare delivery performance across customer states

WITH delivery_performance AS (
    SELECT
        c.customer_state,
        o.order_id,
        TIMESTAMPDIFF(
            DAY,
            o.order_purchase_timestamp,
            o.order_delivered_customer_date
        ) AS actual_delivery_days,
        CASE
            WHEN o.order_delivered_customer_date
                 <= o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END AS on_time
    FROM raw_olist_orders_dataset AS o
    JOIN raw_olist_customers_dataset AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_delivered_customer_date <> ''
      AND o.order_estimated_delivery_date <> ''
)

SELECT
    customer_state,
    COUNT(*) AS total_orders,
    SUM(on_time) AS on_time_orders,
    ROUND(AVG(on_time) * 100, 2) AS on_time_percentage,
    ROUND(AVG(actual_delivery_days), 2) AS average_delivery_days
FROM delivery_performance
GROUP BY customer_state
ORDER BY on_time_percentage DESC;

