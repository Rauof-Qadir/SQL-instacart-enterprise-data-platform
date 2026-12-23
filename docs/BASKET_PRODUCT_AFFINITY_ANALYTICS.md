# 🛒 Basket & Product Affinity Intelligence

<p align="center">

**Enterprise Instacart Data Analytics Platform**

Advanced SQL Analytics · Market Basket Analysis · Association Rule Mining · PostgreSQL

</p>

<p align="center">

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-4169E1?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-4479A1)
![Analytics](https://img.shields.io/badge/Analytics-Market%20Basket-8A2BE2)
![Validation](https://img.shields.io/badge/Validation-18%2F18%20PASS-success)
![Performance](https://img.shields.io/badge/Query%20Optimization-Indexed-brightgreen)

</p>

---

## 1. Project Overview

The **Basket & Product Affinity Intelligence** module is an advanced analytics component of the Instacart Enterprise Data Platform.

It transforms more than 33 million order-item records into actionable retail intelligence by analyzing:

- Shopping basket composition and size distribution.
- Single-item versus multi-item purchasing behavior.
- Product co-occurrence patterns.
- Product association strength using Support, Confidence, and Lift.
- Potential cross-selling and product recommendation opportunities.

The module uses PostgreSQL materialized views, analytical SQL, indexing, automated data validation, and execution-plan benchmarking.

**Business objective:** Understand what customers purchase together and identify product combinations that may support cross-selling, merchandising, and recommendation strategies.

## 2. Dataset & Analytical Scope

| Metric | Value |
|---|---:|
| Total source orders | 3,421,083 |
| Orders containing items | 3,346,083 |
| Total order-item records | 33,819,106 |
| Products in catalog | 49,688 |
| Products selected for affinity analysis | 100 |
| Observed product pairs | 4,945 |

### Analytical Scope

Product affinity calculations are restricted to the **100 most frequently purchased products**.

The maximum possible number of unique unordered pairs is:

\[
\frac{100(100-1)}{2}=4,950
\]

Of these combinations, 4,945 had at least one observed co-purchase.

This scope keeps the analysis focused on frequently purchased products while controlling the computational complexity of pair generation.

## 3. Basket Size Intelligence

### 3.1 Key Performance Indicators

| KPI | Result |
|---|---:|
| Total baskets | 3,346,083 |
| Average basket size | 10.11 items |
| Median basket size | 8 items |
| Minimum basket size | 1 item |
| Maximum basket size | 145 items |
| Single-item baskets | 163,593 |
| Multi-item baskets | 3,182,490 |
| Multi-item basket percentage | 95.11% |

### 3.2 Business Insights

**Multi-item purchasing dominates**

Approximately 95.11% of baskets contain multiple products. This creates opportunities for product bundling, complementary recommendations, and cross-selling.

**Average basket size**

Customers purchase approximately 10.11 items per basket on average, while the median of 8 provides a more representative view of the typical basket.

**Reorder behavior inside baskets**

| Item classification | Items |
|---|---:|
| Reordered items | 19,955,360 |
| First-time items | 13,863,746 |
| Total | 33,819,106 |

Overall item reorder rate:

\[
\frac{19,955,360}{33,819,106}\times100
=59.01\%
\]

This indicates that previously purchased products account for approximately 59.01% of item records.

## 4. Product Affinity & Market Basket Analysis

### 4.1 Methodology

Market Basket Analysis identifies products frequently purchased together.

The analysis uses the following metrics:

**Support**

Measures how frequently two products appear together across all baskets.

\[
Support(A,B)=\frac{Orders(A\cap B)}{Total\ Baskets}
\]

**Confidence A → B**

Measures the percentage of baskets containing product A that also contain product B.

\[
Confidence(A\rightarrow B)=
\frac{Orders(A\cap B)}{Orders(A)}
\]

**Confidence B → A**

Measures the reverse conditional purchasing relationship.

\[
Confidence(B\rightarrow A)=
\frac{Orders(A\cap B)}{Orders(B)}
\]

**Lift**

Measures the strength of association between two products relative to their independent occurrence.

\[
Lift(A,B)=
\frac{Orders(A\cap B)\times Total\ Baskets}
{Orders(A)\times Orders(B)}
\]

### 4.2 Interpreting Lift

| Lift | Interpretation |
|---|---|
| Greater than 1 | Positive association |
| Equal to 1 | Approximately independent |
| Less than 1 | Negative association |

A higher lift indicates a stronger positive association relative to the products' individual purchase frequencies.

Lift does not establish causation.

## 5. Strongest Product Associations

The following combinations were identified using a minimum threshold of 10,000 co-purchase baskets, then ranked by lift.

| Product A | Product B | Pair Orders | Lift |
|---|---|---:|---:|
| Lime Sparkling Water | Sparkling Water Grapefruit | 13,789 | **12.0019** |
| Limes | Bunched Cilantro | 13,049 | **6.2743** |
| Jalapeno Peppers | Limes | 11,940 | **6.1272** |
| Organic Garlic | Organic Ginger Root | 11,236 | **6.1001** |
| Limes | Organic Cilantro | 18,572 | **5.8005** |
| Organic Yellow Onion | Organic Garlic | 22,923 | **5.7189** |
| Organic Garlic | Organic Italian Parsley Bunch | 12,031 | **5.6065** |
| Strawberries | Raspberries | 12,764 | **4.6913** |
| Organic Yellow Onion | Organic Small Bunch Celery | 11,465 | **4.6086** |
| Organic Red Onion | Organic Garlic | 10,533 | **4.3689** |

### Key Business Insights

**1. Strong beverage association**

Lime Sparkling Water and Sparkling Water Grapefruit have a lift of 12.0019, indicating a particularly strong association within the analyzed dataset.

**2. Complementary cooking ingredients**

Limes, cilantro, jalapenos, garlic, ginger, and onions show several strong co-purchasing relationships.

These patterns may help retailers design complementary product recommendations and merchandising arrangements.

**3. Fruit combinations**

Strawberries and raspberries show a lift of 4.6913, suggesting a positive association.

**4. Cross-selling opportunities**

Products with strong lift and sufficient transaction frequency can be candidates for recommendation experiments, subject to further evaluation.

*These are observational associations, not causal relationships or guaranteed sales opportunities.*

## 6. Technical Architecture

### Analytics Pipeline

```text
warehouse.fact_order_item
          |
          v
   Basket Size Analysis
          |
          v
 warehouse.mv_basket_size
          |
          +----------------------+
          |                      |
          v                      v
  Basket KPIs             Total Basket Count
                                 |
                                 v
                    Top 100 Purchased Products
                                 |
                                 v
                       Product Co-occurrence
                                 |
                                 v
                      Product Pair Aggregation
                                 |
                                 v
                    Support / Confidence / Lift
                                 |
                                 v
                  warehouse.mv_product_affinity
                                 |
                                 v
                    Business Intelligence
```

### Materialized Views

**1. `warehouse.mv_basket_size`**

One row per order containing items.

Key fields:

- `order_id`
- `basket_size`
- `reordered_items`
- `first_time_items`
- `basket_reorder_rate_pct`

**2. `warehouse.mv_product_affinity`**

One row per observed unordered product pair.

Key fields:

- `product_a_key`
- `product_a`
- `product_b_key`
- `product_b`
- `pair_orders`
- `product_a_orders`
- `product_b_orders`
- `total_baskets`
- `support_pct`
- `confidence_a_to_b_pct`
- `confidence_b_to_a_pct`
- `lift`

## 7. Database Optimization

The analytics module uses dedicated indexes to support efficient analytical queries.

| Index | Purpose |
|---|---|
| `idx_mv_basket_size_order_id` | Unique basket lookup |
| `idx_mv_basket_size_size` | Basket size filtering and aggregation |
| `idx_mv_product_affinity_pair` | Unique product pair lookup |
| `idx_mv_product_affinity_pair_orders` | Pair frequency filtering |
| `idx_mv_product_affinity_lift` | Lift-based ranking |

Materialized views avoid repeatedly calculating expensive aggregations over the original 33.8 million order-item records.

## 8. Data Quality & Validation

Automated SQL validation was implemented for both materialized views.

### Validation Summary

| Module | Tests | Passed | Failed |
|---|---:|---:|---:|
| Basket Size Analytics | 9 | 9 | 0 |
| Product Affinity Analytics | 9 | 9 | 0 |
| **Total** | **18** | **18** | **0** |

### Basket Size Validation

- Basket count reconciliation.
- Duplicate basket key detection.
- Invalid basket size detection.
- Total item reconciliation.
- Reordered item reconciliation.
- First-time item reconciliation.
- Basket item classification.
- Reorder rate calculation.
- Reorder rate range validation.

### Product Affinity Validation

- Product pair count verification.
- Duplicate product pair detection.
- Product key ordering.
- Pair order count validation.
- Support calculation verification.
- Confidence A → B verification.
- Confidence B → A verification.
- Lift calculation verification.
- Metric range validation.

**Result: 18/18 automated validation checks passed.**

## 9. Query Performance Benchmarking

Performance was measured using PostgreSQL:

```sql
EXPLAIN (ANALYZE, BUFFERS)
```

### 9.1 Product Affinity Benchmark

Query: Retrieve the 20 strongest product associations with at least 10,000 co-purchase baskets.

| Metric | Result |
|---|---:|
| Execution time | 5.272 ms |
| Planning time | 15.145 ms |
| Shared buffer hits | 219 |
| Rows returned | 20 |
| Index used | `idx_mv_product_affinity_lift` |
| Scan type | Index Scan |

**Observation:** PostgreSQL used the lift index to retrieve the highest-ranked associations efficiently.

### 9.2 Basket Size Benchmark

Query: Aggregate baskets by basket size and calculate their percentage distribution.

| Metric | Result |
|---|---:|
| Execution time | 778.233 ms |
| Planning time | 18.869 ms |
| Output groups | 113 |
| Parallel workers launched | 2 |
| Index used | `idx_mv_basket_size_size` |
| Scan type | Parallel Index Only Scan |

**Observation:** PostgreSQL used parallel index-only scanning and aggregation to process the basket distribution.

*Benchmark timings represent individual observed runs. Results depend on hardware, cache state, PostgreSQL configuration, and concurrent database workload.*

## 10. Repository Structure

```text
SQL-instacart-enterprise-data-platform/
│
├── sql/
│   └── analytics/
│       ├── 12_basket_product_affinity.sql
│       ├── 13_product_affinity_materialized_view.sql
│       ├── 14_validate_product_affinity.sql
│       └── 15_validate_basket_size.sql
│
├── docs/
│   └── BASKET_PRODUCT_AFFINITY_ANALYTICS.md
│
└── README.md
```

## 11. Business Applications

The analytics outputs can support:

| Business Function | Potential Application |
|---|---|
| Product Recommendations | Suggest complementary products |
| Cross-Selling | Identify relevant product combinations |
| Merchandising | Improve complementary product placement |
| Category Management | Understand related purchasing patterns |
| Bundling Strategy | Explore potential product bundles |
| Retail Analytics | Understand basket composition |
| Recommendation Systems | Generate candidate product associations |

These are potential applications. Actual business impact would require experimentation and additional commercial data.

## 12. Limitations & Assumptions

- Product affinity analysis is restricted to the top 100 products by purchase frequency.
- Only observed co-purchase pairs are stored.
- Support uses all 3,346,083 baskets containing at least one item as its denominator.
- Product pair combinations are unordered and counted once per basket.
- Lift and confidence measure association, not causation.
- The dataset does not provide actual product prices, revenue, margins, or profit.
- The available ordering fields do not provide real calendar transaction dates.
- Test orders do not contain corresponding item-level product records in this dataset.
- Materialized views require refreshes when underlying warehouse data changes.

## 13. Future Enhancements

Potential extensions include:

- Expand product affinity analysis beyond the top 100 products.
- Introduce minimum support and confidence thresholds configurable by analysts.
- Build category-level affinity intelligence.
- Develop recommendation candidate datasets.
- Evaluate association rules using offline recommendation metrics.
- Integrate affinity outputs into an API or BI dashboard.
- Automate materialized view refresh and validation workflows.

## 14. Technologies Used

- PostgreSQL 18
- Advanced SQL
- Common Table Expressions (CTEs)
- Window Functions
- Materialized Views
- Aggregate Functions
- Association Rule Mining
- B-tree Indexing
- Query Execution Plans
- Data Quality Validation
- Performance Benchmarking

---

## Final Project Achievement

This module demonstrates the ability to transform large-scale transactional data into structured retail intelligence using advanced SQL and PostgreSQL optimization techniques.

**Verified achievements:**

- 33.8 million order-item records analyzed.
- 3.34 million shopping baskets processed.
- 4,945 observed product associations generated.
- 18 automated validation checks passed.
- Indexed product affinity query executed in approximately 5.27 ms.
- Parallel basket distribution benchmark completed.

**Portfolio focus:** Advanced SQL Analytics · Enterprise Data Warehousing · Market Basket Analysis · Data Quality Engineering · Database Performance Optimization.
