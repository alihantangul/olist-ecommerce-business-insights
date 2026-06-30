-- Olist e-commerce analysis
-- 04 | Delivery performance and customer satisfaction
-- Dialect: Google BigQuery Standard SQL

-- ---------------------------------------------------------------------------
-- 1. Delivery KPI summary
-- ---------------------------------------------------------------------------
SELECT
  COUNT(*) AS delivered_orders,
  ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
  AVG(CASE WHEN days_vs_estimate > 0 THEN 1 ELSE 0 END)
    AS late_delivery_rate,
  ROUND(AVG(review_score), 2) AS avg_review_score
FROM `olist.analysis_order_mart`
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

-- ---------------------------------------------------------------------------
-- 2. Review scores for late vs on-time/early deliveries
-- ---------------------------------------------------------------------------
SELECT
  CASE
    WHEN days_vs_estimate > 0 THEN 'Late'
    ELSE 'On time / early'
  END AS delivery_status,
  COUNT(*) AS reviewed_orders,
  ROUND(AVG(review_score), 2) AS avg_review_score,
  ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
  ROUND(AVG(days_vs_estimate), 2) AS avg_days_vs_estimate
FROM `olist.analysis_order_mart`
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND review_score IS NOT NULL
GROUP BY delivery_status
ORDER BY delivery_status;

-- ---------------------------------------------------------------------------
-- 3. Review score by delivery timing bucket
-- ---------------------------------------------------------------------------
SELECT
  CASE
    WHEN days_vs_estimate <= -8 THEN '8+ days early'
    WHEN days_vs_estimate BETWEEN -7 AND -1 THEN '1-7 days early'
    WHEN days_vs_estimate = 0 THEN 'On estimate'
    WHEN days_vs_estimate BETWEEN 1 AND 7 THEN '1-7 days late'
    ELSE '8+ days late'
  END AS delivery_timing,
  COUNT(*) AS reviewed_orders,
  ROUND(AVG(review_score), 2) AS avg_review_score
FROM `olist.analysis_order_mart`
WHERE order_status = 'delivered'
  AND days_vs_estimate IS NOT NULL
  AND review_score IS NOT NULL
GROUP BY delivery_timing
ORDER BY MIN(days_vs_estimate);

-- ---------------------------------------------------------------------------
-- 4. Seller delivery monitoring
-- Delivery is recorded at order level. One order may include several sellers,
-- so the result is an operational monitoring view rather than causal ranking.
-- ---------------------------------------------------------------------------
WITH order_sellers AS (
  SELECT DISTINCT order_id, seller_id
  FROM `olist.olist_order_items_dataset`
)

SELECT
  os.seller_id,
  COUNT(DISTINCT m.order_id) AS delivered_orders,
  ROUND(AVG(m.delivery_days), 2) AS avg_delivery_days,
  AVG(CASE WHEN m.days_vs_estimate > 0 THEN 1 ELSE 0 END)
    AS late_delivery_rate,
  ROUND(AVG(m.review_score), 2) AS avg_review_score
FROM `olist.analysis_order_mart` AS m
JOIN order_sellers AS os
  USING (order_id)
WHERE m.order_status = 'delivered'
  AND m.order_delivered_customer_date IS NOT NULL
GROUP BY os.seller_id
HAVING COUNT(DISTINCT m.order_id) >= 50
ORDER BY late_delivery_rate DESC, delivered_orders DESC;
