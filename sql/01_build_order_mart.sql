-- Olist e-commerce analysis
-- 01 | Reusable order-level analytical view
-- Dialect: Google BigQuery Standard SQL
-- The queries use the `olist` dataset in the active BigQuery project.

-- Items, payments, and reviews are aggregated to one row per order before
-- joining. This prevents double-counting caused by one-to-many relationships.
CREATE OR REPLACE VIEW `olist.analysis_order_mart` AS
WITH item_totals AS (
  SELECT
    order_id,
    SUM(price) AS item_revenue,
    SUM(freight_value) AS freight_value,
    COUNT(*) AS item_count
  FROM `olist.olist_order_items_dataset`
  GROUP BY order_id
),

payment_totals AS (
  SELECT
    order_id,
    SUM(payment_value) AS payment_value,
    COUNT(*) AS payment_count
  FROM `olist.olist_order_payments_dataset`
  GROUP BY order_id
),

review_totals AS (
  SELECT
    order_id,
    AVG(review_score) AS review_score,
    COUNT(*) AS review_count
  FROM `olist.olist_order_reviews_dataset`
  GROUP BY order_id
)

SELECT
  o.order_id,
  o.customer_id,
  c.customer_unique_id,
  c.customer_city,
  c.customer_state,
  o.order_status,
  o.order_purchase_timestamp,
  o.order_approved_at,
  o.order_delivered_carrier_date,
  o.order_delivered_customer_date,
  o.order_estimated_delivery_date,
  i.item_revenue,
  i.freight_value,
  i.item_count,
  p.payment_value,
  p.payment_count,
  r.review_score,
  r.review_count,
  TIMESTAMP_DIFF(
    o.order_delivered_customer_date,
    o.order_purchase_timestamp,
    DAY
  ) AS delivery_days,
  TIMESTAMP_DIFF(
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    DAY
  ) AS days_vs_estimate
FROM `olist.olist_orders_dataset` AS o
LEFT JOIN `olist.olist_customers_dataset` AS c
  USING (customer_id)
LEFT JOIN item_totals AS i
  USING (order_id)
LEFT JOIN payment_totals AS p
  USING (order_id)
LEFT JOIN review_totals AS r
  USING (order_id);

