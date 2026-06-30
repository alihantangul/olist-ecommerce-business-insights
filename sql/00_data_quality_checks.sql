-- Olist e-commerce analysis
-- 00 | Data quality checks
-- Dialect: Google BigQuery Standard SQL
-- The queries use the `olist` dataset in the active BigQuery project.

-- ---------------------------------------------------------------------------
-- 1. Row counts
-- ---------------------------------------------------------------------------
SELECT 'orders' AS table_name, COUNT(*) AS row_count
FROM `olist.olist_orders_dataset`
UNION ALL
SELECT 'order_items', COUNT(*)
FROM `olist.olist_order_items_dataset`
UNION ALL
SELECT 'payments', COUNT(*)
FROM `olist.olist_order_payments_dataset`
UNION ALL
SELECT 'reviews', COUNT(*)
FROM `olist.olist_order_reviews_dataset`
UNION ALL
SELECT 'customers', COUNT(*)
FROM `olist.olist_customers_dataset`
UNION ALL
SELECT 'products', COUNT(*)
FROM `olist.olist_products_dataset`
UNION ALL
SELECT 'sellers', COUNT(*)
FROM `olist.olist_sellers_dataset`
UNION ALL
SELECT 'geolocation', COUNT(*)
FROM `olist.olist_geolocation_dataset`
UNION ALL
SELECT 'category_translation', COUNT(*)
FROM `olist.product_category_name_translation`
ORDER BY table_name;

-- ---------------------------------------------------------------------------
-- 2. Duplicate checks for expected primary keys
-- Expected result: zero rows for each query.
-- ---------------------------------------------------------------------------
SELECT order_id, COUNT(*) AS row_count
FROM `olist.olist_orders_dataset`
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT customer_id, COUNT(*) AS row_count
FROM `olist.olist_customers_dataset`
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS row_count
FROM `olist.olist_products_dataset`
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT seller_id, COUNT(*) AS row_count
FROM `olist.olist_sellers_dataset`
GROUP BY seller_id
HAVING COUNT(*) > 1;

-- ---------------------------------------------------------------------------
-- 3. Missing-value profile for analysis-critical fields
-- Missing delivery dates are expected for non-delivered orders.
-- ---------------------------------------------------------------------------
SELECT
  COUNT(*) AS total_orders,
  SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS missing_customer_id,
  SUM(CASE WHEN order_status IS NULL THEN 1 ELSE 0 END) AS missing_order_status,
  SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END)
    AS missing_purchase_timestamp,
  SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END)
    AS missing_delivery_date,
  SUM(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END)
    AS missing_estimated_date
FROM `olist.olist_orders_dataset`;

SELECT
  COUNT(*) AS total_items,
  SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS missing_product_id,
  SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END) AS missing_seller_id,
  SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS missing_price,
  SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS missing_freight,
  SUM(CASE WHEN price < 0 THEN 1 ELSE 0 END) AS negative_price,
  SUM(CASE WHEN freight_value < 0 THEN 1 ELSE 0 END) AS negative_freight
FROM `olist.olist_order_items_dataset`;

SELECT
  COUNT(*) AS total_products,
  SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END)
    AS missing_category_name
FROM `olist.olist_products_dataset`;

SELECT
  COUNT(*) AS total_reviews,
  SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) AS missing_review_score,
  SUM(CASE WHEN review_score NOT BETWEEN 1 AND 5 THEN 1 ELSE 0 END)
    AS invalid_review_score
FROM `olist.olist_order_reviews_dataset`;

-- ---------------------------------------------------------------------------
-- 4. Relationship checks
-- ---------------------------------------------------------------------------
SELECT COUNT(*) AS order_items_without_order
FROM `olist.olist_order_items_dataset` AS oi
LEFT JOIN `olist.olist_orders_dataset` AS o
  USING (order_id)
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS orders_without_customer
FROM `olist.olist_orders_dataset` AS o
LEFT JOIN `olist.olist_customers_dataset` AS c
  USING (customer_id)
WHERE c.customer_id IS NULL;
