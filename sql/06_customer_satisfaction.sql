
-- Olist Brazilian E-Commerce Analysis
-- 06: Customer Satisfaction Analysis
-- Database: olist_analysis


USE olist_analysis;


-- 1. Calculate average review score per order

WITH order_reviews AS (
SELECT
  order_id,
  AVG(review_score) AS average_review_score
  FROM raw_olist_order_reviews_dataset
  GROUP BY order_id
  )

SELECT
  COUNT(*) AS orders_with_reviews,
  ROUND(AVG(average_review_score), 2) AS overall_average_score
  FROM order_reviews;


-- 2. Compare review scores between on-time and late deliveries

WITH order_reviews AS (
SELECT
	order_id,
	AVG(review_score) AS average_review_score
	FROM raw_olist_order_reviews_dataset
	GROUP BY order_id
),

delivery AS (
SELECT
	order_id,
	CASE
	WHEN order_delivered_customer_date <= order_estimated_delivery_date
	THEN 'On_time' ELSE 'Late' END AS delivery_status
	FROM raw_olist_orders_dataset
	WHERE order_delivered_customer_date <> ''
	AND order_estimated_delivery_date <> ''
)

SELECT
	d.delivery_status,
	COUNT(*) AS order_count,
	ROUND(AVG(r.average_review_score), 2) AS avg_score
	FROM delivery AS d
	JOIN order_reviews AS r
	ON d.order_id = r.order_id
	GROUP BY d.delivery_status
	ORDER BY avg_score DESC;
