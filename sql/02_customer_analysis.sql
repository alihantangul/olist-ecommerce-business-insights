-- Olist e-commerce analysis
-- 02 | Customer behaviour
-- Dialect: Google BigQuery Standard SQL

-- ---------------------------------------------------------------------------
-- 1. Customer KPI summary
-- Observed customer value is a period total, not predictive CLV.
-- ---------------------------------------------------------------------------
WITH customer_orders AS (
  SELECT
    customer_unique_id,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(item_revenue) AS observed_customer_value
  FROM `olist.analysis_order_mart`
  WHERE order_status = 'delivered'
  GROUP BY customer_unique_id
)

SELECT
  (
    SELECT AVG(item_revenue)
    FROM `olist.analysis_order_mart`
    WHERE order_status = 'delivered'
  ) AS average_order_value,
  AVG(observed_customer_value) AS avg_observed_customer_value,
  AVG(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customer_rate,
  AVG(order_count) AS avg_orders_per_customer
FROM customer_orders;

-- ---------------------------------------------------------------------------
-- 2. Highest-value customers
-- ---------------------------------------------------------------------------
SELECT
  customer_unique_id,
  COUNT(DISTINCT order_id) AS order_count,
  ROUND(SUM(item_revenue), 2) AS observed_customer_value,
  ROUND(AVG(item_revenue), 2) AS average_order_value
FROM `olist.analysis_order_mart`
WHERE order_status = 'delivered'
GROUP BY customer_unique_id
ORDER BY observed_customer_value DESC
LIMIT 10;

-- ---------------------------------------------------------------------------
-- 3. Purchase-frequency distribution
-- ---------------------------------------------------------------------------
WITH customer_orders AS (
  SELECT
    customer_unique_id,
    COUNT(DISTINCT order_id) AS order_count
  FROM `olist.analysis_order_mart`
  WHERE order_status = 'delivered'
  GROUP BY customer_unique_id
)

SELECT
  order_count,
  COUNT(*) AS customers
FROM customer_orders
GROUP BY order_count
ORDER BY order_count;

-- ---------------------------------------------------------------------------
-- 4. Average days between repeat purchases
-- ---------------------------------------------------------------------------
WITH sequenced_orders AS (
  SELECT
    customer_unique_id,
    order_purchase_timestamp,
    LAG(order_purchase_timestamp) OVER (
      PARTITION BY customer_unique_id
      ORDER BY order_purchase_timestamp
    ) AS previous_purchase_timestamp
  FROM `olist.analysis_order_mart`
  WHERE order_status = 'delivered'
),

repeat_intervals AS (
  SELECT
    customer_unique_id,
    TIMESTAMP_DIFF(
      order_purchase_timestamp,
      previous_purchase_timestamp,
      DAY
    ) AS days_between_orders
  FROM sequenced_orders
  WHERE previous_purchase_timestamp IS NOT NULL
)

SELECT
  COUNT(*) AS repeat_intervals,
  ROUND(AVG(days_between_orders), 1) AS avg_days_between_orders
FROM repeat_intervals;
