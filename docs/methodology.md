# Methodology and metric definitions

## Scope

The report focuses on three business questions:

1. How did delivered-order revenue develop over time and which categories
   contributed most?
2. What do average order value and repeat purchasing indicate about customer
   behaviour?
3. How is delivery performance associated with customer review scores?

Geographic performance is included as a supporting view.

## Analytical grain

`analysis_order_mart` contains one row per order. Order items, payments, and
reviews are aggregated before they are joined to the orders table. This avoids
fan-out and double-counting when an order has multiple items, payments, or
reviews.

## Metric definitions

| Metric | Definition |
|---|---|
| Item revenue | Sum of item `price`, excluding freight, for delivered orders |
| AOV | Delivered item revenue divided by delivered orders |
| Observed customer value | Average delivered item revenue per `customer_unique_id` during the dataset period |
| Repeat-customer rate | Share of delivered-order customers with more than one distinct order |
| Delivery time | Calendar days from purchase timestamp to customer delivery timestamp |
| Late delivery | Actual customer delivery date is after the estimated delivery date |
| Review score | Average order-level review score; multiple reviews are averaged before joining |

## Reporting period

The full dataset runs from September 2016 to October 2018. Monthly trend charts
use January 2017 through August 2018 because the boundary months are partial.
The year-over-year comparison uses January–August in both 2017 and 2018.

## Limitations

- The dataset is historical and does not represent current Olist performance.
- Item revenue excludes freight and is not profit or net revenue.
- The data does not contain marketing spend, acquisition channels, inventory,
  cost of goods sold, or competitor information. CAC, inventory turnover,
  margin, fraud effectiveness, and competitor comparisons therefore cannot be
  calculated responsibly.
- Review results show association, not causation.
- "Observed customer value" is a descriptive period total, not a predictive
  lifetime-value model.

