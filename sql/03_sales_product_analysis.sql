-- Olist e-commerce analysis
-- 03 | Revenue and product performance
-- Dialect: Google BigQuery Standard SQL

-- ---------------------------------------------------------------------------
-- 1. Monthly delivered-order revenue and running total
-- Boundary months are excluded because they are partial.
-- ---------------------------------------------------------------------------
WITH monthly_sales AS (
  SELECT
    DATE_TRUNC(DATE(order_purchase_timestamp), MONTH) AS order_month,
    COUNT(DISTINCT order_id) AS delivered_orders,
    SUM(item_revenue) AS item_revenue,
    AVG(item_revenue) AS average_order_value
  FROM `olist.analysis_order_mart`
  WHERE order_status = 'delivered'
    AND order_purchase_timestamp >= TIMESTAMP('2017-01-01')
    AND order_purchase_timestamp < TIMESTAMP('2018-09-01')
  GROUP BY order_month
)

SELECT
  order_month,
  delivered_orders,
  ROUND(item_revenue, 2) AS item_revenue,
  ROUND(average_order_value, 2) AS average_order_value,
  ROUND(
    SUM(item_revenue) OVER (ORDER BY order_month),
    2
  ) AS cumulative_item_revenue
FROM monthly_sales
ORDER BY order_month;

-- ---------------------------------------------------------------------------
-- 2. Like-for-like Jan-Aug revenue growth: 2017 vs 2018
-- ---------------------------------------------------------------------------
WITH yearly_sales AS (
  SELECT
    EXTRACT(YEAR FROM order_purchase_timestamp) AS order_year,
    SUM(item_revenue) AS item_revenue
  FROM `olist.analysis_order_mart`
  WHERE order_status = 'delivered'
    AND EXTRACT(MONTH FROM order_purchase_timestamp) BETWEEN 1 AND 8
    AND EXTRACT(YEAR FROM order_purchase_timestamp) IN (2017, 2018)
  GROUP BY order_year
)

SELECT
  MAX(CASE WHEN order_year = 2017 THEN item_revenue END)
    AS revenue_2017_jan_aug,
  MAX(CASE WHEN order_year = 2018 THEN item_revenue END)
    AS revenue_2018_jan_aug,
  (
    MAX(CASE WHEN order_year = 2018 THEN item_revenue END)
    / MAX(CASE WHEN order_year = 2017 THEN item_revenue END)
  ) - 1 AS year_over_year_growth
FROM yearly_sales;

-- ---------------------------------------------------------------------------
-- 3. Category performance
-- ---------------------------------------------------------------------------
SELECT
  CASE
    WHEN t.product_category_name_english IS NOT NULL
      THEN t.product_category_name_english
    WHEN p.product_category_name IS NOT NULL
      THEN p.product_category_name
    ELSE 'unknown'
  END AS category,
  COUNT(*) AS items_sold,
  COUNT(DISTINCT oi.order_id) AS orders,
  ROUND(SUM(oi.price), 2) AS item_revenue,
  ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM `olist.olist_order_items_dataset` AS oi
JOIN `olist.olist_orders_dataset` AS o
  USING (order_id)
LEFT JOIN `olist.olist_products_dataset` AS p
  USING (product_id)
LEFT JOIN `olist.product_category_name_translation` AS t
  USING (product_category_name)
LEFT JOIN (
  SELECT order_id, AVG(review_score) AS review_score
  FROM `olist.olist_order_reviews_dataset`
  GROUP BY order_id
) AS r
  USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY item_revenue DESC;

-- ---------------------------------------------------------------------------
-- 4. Product ranking by delivered item revenue
-- ---------------------------------------------------------------------------
WITH product_sales AS (
  SELECT
    oi.product_id,
    CASE
      WHEN t.product_category_name_english IS NOT NULL
        THEN t.product_category_name_english
      WHEN p.product_category_name IS NOT NULL
        THEN p.product_category_name
      ELSE 'unknown'
    END AS category,
    COUNT(*) AS items_sold,
    SUM(oi.price) AS item_revenue
  FROM `olist.olist_order_items_dataset` AS oi
  JOIN `olist.olist_orders_dataset` AS o
    USING (order_id)
  LEFT JOIN `olist.olist_products_dataset` AS p
    USING (product_id)
  LEFT JOIN `olist.product_category_name_translation` AS t
    USING (product_category_name)
  WHERE o.order_status = 'delivered'
  GROUP BY oi.product_id, category
),

ranked_products AS (
  SELECT
    product_id,
    category,
    items_sold,
    item_revenue,
    RANK() OVER (ORDER BY item_revenue DESC) AS revenue_rank
  FROM product_sales
)

SELECT
  product_id,
  category,
  items_sold,
  ROUND(item_revenue, 2) AS item_revenue,
  revenue_rank
FROM ranked_products
WHERE revenue_rank <= 10
ORDER BY revenue_rank;
