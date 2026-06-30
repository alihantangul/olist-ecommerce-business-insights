# Olist E-Commerce Analysis: SQL & Business Insights

![BigQuery](https://img.shields.io/badge/BigQuery-Standard_SQL-4285F4?logo=googlebigquery&logoColor=white)
![Analysis](https://img.shields.io/badge/Analysis-E--commerce-1F7A8C)
![Report](https://img.shields.io/badge/Report-PDF-F4A261)

An analysis of the Brazilian Olist marketplace dataset using Google BigQuery
Standard SQL. The project examines revenue, customer behaviour, category
performance, delivery timing, review scores, and geographic concentration.

[View the PDF report](report/olist_business_insights.pdf) |
[Review the SQL queries](sql) |
[Read the methodology](docs/methodology.md)

## Project objective

The objective was to turn nine related e-commerce tables into a clear
order-level analysis and answer three practical business questions:

1. How did delivered item revenue develop, and which categories contributed
   most?
2. What do average order value and repeat purchasing indicate about customer
   behaviour?
3. How is delivery timing associated with customer review scores?

Geographic performance was included as a supporting analysis.

## Analysis workflow

```mermaid
flowchart LR
    A["Olist CSV files"] --> B["BigQuery tables"]
    B --> C["Data-quality checks"]
    C --> D["Order-level analytical view"]
    D --> E["Customer analysis"]
    D --> F["Revenue and product analysis"]
    D --> G["Delivery and review analysis"]
    D --> H["Geographic analysis"]
    E --> I["Business findings and PDF report"]
    F --> I
    G --> I
    H --> I
```

Order items, payments, and reviews were aggregated before being joined to the
orders table. This keeps the analytical view at one row per order and prevents
one-to-many joins from duplicating revenue or order counts.

## Key findings

| Metric | Result |
|---|---:|
| Delivered orders | 96,478 |
| Delivered item revenue | R$13.22M |
| Average order value | R$137 |
| Jan-Aug revenue growth, 2018 vs 2017 | 141% |
| Repeat-customer rate | 3.0% |
| Late-delivery rate | 6.8% |

- Late deliveries averaged a **2.27** review score, compared with **4.29** for
  orders delivered on time or early. This is an association, not proof of
  causality.
- The five highest-revenue categories generated **39.8%** of delivered item
  revenue.
- Customers in Sao Paulo state generated **38.3%** of delivered item revenue.

## Selected visuals

![Monthly delivered item revenue](assets/charts/monthly_revenue.png)

![Top categories by item revenue](assets/charts/category_revenue.png)

![Late versus on-time review scores](assets/charts/delivery_review_score.png)

## Data model

![Olist entity relationship diagram](assets/olist_erd.png)

The supplied review CSV does not include the review-title or review-message
fields shown in the diagram. Text analysis was therefore excluded.

## SQL files

| File | Purpose |
|---|---|
| [`00_data_quality_checks.sql`](sql/00_data_quality_checks.sql) | Checks row counts, duplicate keys, missing values, invalid values, and unmatched relationships |
| [`01_build_order_mart.sql`](sql/01_build_order_mart.sql) | Creates the reusable one-row-per-order analytical view |
| [`02_customer_analysis.sql`](sql/02_customer_analysis.sql) | Calculates AOV, observed customer value, repeat rate, top customers, and purchase intervals |
| [`03_sales_product_analysis.sql`](sql/03_sales_product_analysis.sql) | Analyses monthly revenue, comparable growth, categories, and product rankings |
| [`04_delivery_satisfaction_analysis.sql`](sql/04_delivery_satisfaction_analysis.sql) | Compares delivery timing with review scores and provides seller-level monitoring |
| [`05_geographic_analysis.sql`](sql/05_geographic_analysis.sql) | Compares states, cities, customers, and sellers geographically |

The queries use CTEs, joins, subqueries, `CASE WHEN`, `GROUP BY`, `HAVING`,
`LAG`, `RANK`, and timestamp calculations covered by the project scope.

## Repository structure

```text
.
|-- assets/
|   |-- charts/
|   `-- olist_erd.png
|-- data/
|   `-- README.md
|-- docs/
|   `-- methodology.md
|-- report/
|   `-- olist_business_insights.pdf
|-- sql/
|   |-- 00_data_quality_checks.sql
|   |-- 01_build_order_mart.sql
|   |-- 02_customer_analysis.sql
|   |-- 03_sales_product_analysis.sql
|   |-- 04_delivery_satisfaction_analysis.sql
|   `-- 05_geographic_analysis.sql
|-- .gitignore
`-- LICENSE
```

## How to run

1. Download the
   [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. Import the nine CSV files into a BigQuery dataset named `olist`. The
   expected table names are listed in [`data/README.md`](data/README.md).
3. Select the relevant Google Cloud project in BigQuery.
4. Run the SQL files in numerical order. They reference the `olist` dataset in
   the active project.

## Scope and limitations

The dataset covers September 2016 through October 2018. Because the boundary
months are partial, the monthly chart uses January 2017 through August 2018
and the growth comparison uses January-August in both years.

Item revenue is the sum of product prices for delivered orders. It excludes
freight and should not be interpreted as profit or net revenue. The supplied
tables do not support reliable calculation of CAC, inventory turnover, margin,
returns, fraud effectiveness, or competitor performance.

Metric definitions and additional limitations are documented in
[`docs/methodology.md`](docs/methodology.md).
