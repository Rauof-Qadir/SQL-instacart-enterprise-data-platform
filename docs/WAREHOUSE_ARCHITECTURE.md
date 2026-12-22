
# Instacart Enterprise Data Warehouse Architecture

![Architecture](https://img.shields.io/badge/Architecture-Star%20Schema-blue)
![Model](https://img.shields.io/badge/Model-Dimensional%20Modeling-purple)
![Layer](https://img.shields.io/badge/Layer-Warehouse-success)
![Status](https://img.shields.io/badge/Status-Designed-orange)

## 1. Architecture Objective

Transform validated Instacart staging data into an analytical
warehouse that supports:

- Grocery sales and order analytics
- Product and category performance
- Customer purchasing behavior
- Reorder and retention analysis
- Time-based shopping patterns
- Machine learning feature engineering

## 2. Proposed Star Schema

### Dimension Tables

| Dimension | Grain | Purpose |
|---|---|---|
| dim_product | One row per product | Product and category analysis |
| dim_user | One row per user | Customer behavior analysis |
| dim_date | One row per calendar date | Calendar-based analysis |
| dim_time | One row per hour | Shopping-hour analysis |

### Fact Tables

| Fact Table | Grain | Purpose |
|---|---|---|
| fact_order | One row per order | Order-level analytics |
| fact_order_item | One row per product in an order | Product-level purchasing analytics |

## 3. Source-to-Warehouse Mapping

| Staging Source | Warehouse Target |
|---|---|
| staging.products | dim_product |
| staging.departments | dim_product attributes |
| staging.aisles | dim_product attributes |
| staging.orders | fact_order, dim_user |
| staging.order_products_prior | fact_order_item |
| staging.order_products_train | fact_order_item |

## 4. Important Modeling Decisions

1. Product dimension will use product_id as its business key.
2. User dimension will use user_id as its business key.
3. Order fact will maintain one record per order_id.
4. Order item fact will maintain one record per order-product combination.
5. Prior and train datasets will retain their source dataset identifier.
6. The source order_id and product_id will be retained for traceability.
7. Missing days_since_prior_order values will remain NULL.
8. The original source data will remain unchanged.

## 5. Important Dataset Limitation

The supplied Instacart dataset does not include actual calendar
dates or transaction prices.

Therefore:

- dim_date cannot represent real calendar dates from this source.
- Revenue, sales, profit and monetary KPIs cannot be calculated.
- order_dow and order_hour_of_day support day-of-week and
  hour-of-day behavioral analysis.
- order_number can support customer purchase sequence analysis.

## 6. Future Analytical Capabilities

- Department and aisle performance
- Product reorder rates
- Basket composition analysis
- Customer order frequency
- Day-of-week shopping behavior
- Hourly shopping patterns
- Market basket analysis
- Recommendation and ML feature development

## 7. Warehouse Design Status

Architecture: Designed
Physical Tables: Pending
Data Loading: Pending
Warehouse Validation: Pending
