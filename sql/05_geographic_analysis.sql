-- Olist e-commerce analysis
-- 05 | Geographic performance
-- Dialect: Google BigQuery Standard SQL

-- ---------------------------------------------------------------------------
-- 1. State-level performance
-- ---------------------------------------------------------------------------
SELECT
  customer_state,
  COUNT(DISTINCT order_id) AS delivered_orders,
  ROUND(SUM(item_revenue), 2) AS item_revenue,
  ROUND(AVG(item_revenue), 2) AS average_order_value,
  ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
  ROUND(AVG(review_score), 2) AS avg_review_score
FROM `olist.analysis_order_mart`
WHERE order_status = 'delivered'
GROUP BY customer_state
ORDER BY item_revenue DESC;

-- ---------------------------------------------------------------------------
-- 2. Highest-revenue cities
-- ---------------------------------------------------------------------------
SELECT
  customer_state,
  customer_city,
  COUNT(DISTINCT order_id) AS delivered_orders,
  ROUND(SUM(item_revenue), 2) AS item_revenue,
  ROUND(AVG(item_revenue), 2) AS average_order_value
FROM `olist.analysis_order_mart`
WHERE order_status = 'delivered'
GROUP BY customer_state, customer_city
HAVING COUNT(DISTINCT order_id) >= 50
ORDER BY item_revenue DESC
LIMIT 20;

-- ---------------------------------------------------------------------------
-- 3. Customer and seller distribution by state
-- These are separate population counts and should not be joined at order grain.
-- ---------------------------------------------------------------------------
WITH customer_counts AS (
  SELECT
    customer_state AS state,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
  FROM `olist.olist_customers_dataset`
  GROUP BY state
),

seller_counts AS (
  SELECT
    seller_state AS state,
    COUNT(DISTINCT seller_id) AS sellers
  FROM `olist.olist_sellers_dataset`
  GROUP BY state
)

SELECT
  CASE
    WHEN c.state IS NOT NULL THEN c.state
    ELSE s.state
  END AS state,
  CASE
    WHEN c.unique_customers IS NOT NULL THEN c.unique_customers
    ELSE 0
  END AS unique_customers,
  CASE
    WHEN s.sellers IS NOT NULL THEN s.sellers
    ELSE 0
  END AS sellers
FROM customer_counts AS c
FULL OUTER JOIN seller_counts AS s
  USING (state)
ORDER BY unique_customers DESC;
