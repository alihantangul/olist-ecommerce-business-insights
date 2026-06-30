# Data

This project uses the public Brazilian E-Commerce Public Dataset by Olist.
The raw CSV files are not stored in this repository to keep the repository
lightweight and to avoid redistributing the source dataset.

## Expected BigQuery tables

Upload the nine source CSV files to a BigQuery dataset named `olist` and keep
the following table names:

| Table | Grain |
|---|---|
| `olist_orders_dataset` | One row per order |
| `olist_order_items_dataset` | One row per order item |
| `olist_order_payments_dataset` | One row per payment transaction |
| `olist_order_reviews_dataset` | One row per submitted review |
| `olist_customers_dataset` | One row per order-level customer ID |
| `olist_products_dataset` | One row per product |
| `olist_sellers_dataset` | One row per seller |
| `olist_geolocation_dataset` | Multiple coordinates per ZIP prefix |
| `product_category_name_translation` | One row per translated category |

The SQL files reference this dataset as `olist.table_name`, so they run against
the active Google Cloud project selected in BigQuery.

## Important schema note

The supplied review CSV contains `review_id`, `order_id`, `review_score`,
`review_creation_date`, and `review_answer_timestamp`. It does not contain
review title or message fields, so text analysis is outside this project's
scope.
