# Customer Department Affinity & Preference Intelligence

<p align="center">

  **Enterprise Instacart Data Warehouse — Analytics Module 08**

  <img src="https://img.shields.io/badge/Module-08-2563EB?style=for-the-badge" alt="Module 08" />
  <img src="https://img.shields.io/badge/Database-PostgreSQL_18-336791?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL 18" />
  <img src="https://img.shields.io/badge/Analytics-Materialized_View-0F766E?style=for-the-badge" alt="Materialized View" />
  <img src="https://img.shields.io/badge/Validation-6%2F6_PASS-16A34A?style=for-the-badge" alt="Validation PASS" />

</p>

## 1. Executive Overview

Customer Department Affinity & Preference Intelligence analyzes historical grocery purchasing behavior to identify the departments customers purchase from, their strongest department preferences, and the distribution of their purchasing activity across departments.

This analytics module transforms customer-level and department-level purchase activity into a reusable analytical dataset using PostgreSQL materialized views, window functions, aggregation, and indexing.

The resulting intelligence supports customer segmentation, category personalization, product recommendations, cross-selling analysis, and customer behavior research.

### Key Results

| Metric | Result |
|---|---:|
| Customer-department records | 2,232,789 |
| Unique customers | 206,209 |
| Departments analyzed | 21 |
| Source purchase items reconciled | 32,434,489 |
| Reordered items | 19,126,536 |
| First-time items | 13,307,953 |
| Materialized view indexes | 3 |
| Validation checks | 6/6 PASS |
| Benchmark query execution | 1.731 ms |

## 2. Business Objectives

The module addresses the following business questions:

- Which departments contribute the most to customer purchasing activity?
- What is each customer's most frequently purchased department?
- How much of a customer's total purchasing activity comes from a particular department?
- How frequently do customers reorder products within each department?
- How diversified are customers across grocery departments?
- How concentrated is a customer's purchasing behavior around their preferred department?
- Which customers may benefit from department-specific personalization?

## 3. Data Architecture

The analytical pipeline uses the existing enterprise warehouse and two intermediate aggregation stages.

```text
                 DATA WAREHOUSE
                        |
                        v
             warehouse.fact_order_item
                        |
                        +----------------------+
                        |                      |
                        v                      v
              warehouse.fact_order   warehouse.dim_product
                        |                      |
                        +----------+-----------+
                                   |
                                   v
                    STAGING: PURCHASE-LEVEL DATA
                                   |
                                   v
             warehouse.stg_customer_department_affinity
                                   |
                                   v
                     CUSTOMER-DEPARTMENT AGGREGATION
                                   |
                                   v
             warehouse.stg_customer_department_metrics
                                   |
                                   v
                   CUSTOMER PREFERENCE CALCULATIONS
                                   |
                                   v
             warehouse.mv_customer_department_affinity
                                   |
                    +--------------+--------------+
                    |              |              |
                    v              v              v
                 Customer       Preference     Department
                 Lookup          Ranking        Volume
                 Index           Index           Index
```

### Source Tables

| Table | Purpose |
|---|---|
| `warehouse.fact_order_item` | Historical product-level order activity |
| `warehouse.fact_order` | Customer and order relationships |
| `warehouse.dim_product` | Product and department attributes |

### Intermediate Tables

| Table | Purpose | Records |
|---|---|---:|
| `warehouse.stg_customer_department_affinity` | Purchase-level customer-department staging | 32,434,489 |
| `warehouse.stg_customer_department_metrics` | Aggregated customer-department metrics | 2,232,789 |

Both intermediate tables are UNLOGGED staging tables stored in the dedicated `instacart_temp` tablespace.

### Final Analytical Object

`warehouse.mv_customer_department_affinity`

This materialized view stores one record for each customer-department combination.

It contains purchasing volume, product diversity, order activity, reorder behavior, department preference ranking, and customer-level purchase share.

## 4. Analytical Methodology

### 4.1 Customer Department Purchase Volume

Measures the total number of product items purchased by each customer within a department.

**Formula:**

```text
Total Items Purchased =
    COUNT of customer product purchase records
    grouped by customer and department
```

This metric identifies the departments contributing the greatest historical purchase volume for each customer.

### 4.2 Department Product Diversity

Measures the number of distinct products a customer has purchased within a department.

```text
Distinct Products Purchased =
    COUNT(DISTINCT product_key)
```

This helps distinguish customers who repeatedly purchase a narrow selection of products from those with broader department-level product variety.

### 4.3 Department Order Activity

Counts the number of distinct orders in which a customer purchased products from a department.

```text
Department Orders =
    COUNT(DISTINCT order_id)
```

This metric measures department participation across customer orders.

### 4.4 Department Purchase Share

Measures the percentage of a customer's total purchased items attributable to a particular department.

**Formula:**

```text
Department Purchase Share (%) =

    Department Items Purchased
    ---------------------------  × 100
       Customer Total Items
```

This provides a normalized measure of department preference relative to each customer's total purchase volume.

### 4.5 Department Reorder Rate

Measures the percentage of items purchased in a department that were previously purchased by the same customer.

**Formula:**

```text
Department Reorder Rate (%) =

       Reordered Items
    ---------------------  × 100
       Total Department Items
```

The calculation uses the Instacart `reordered` indicator.

- `1` = Product previously purchased by the customer.
- `0` = First recorded purchase of that product by the customer.

### 4.6 Department Preference Ranking

Departments are ranked independently for each customer according to historical purchase volume.

PostgreSQL `ROW_NUMBER()` assigns the preference rank:

```sql
ROW_NUMBER() OVER (
    PARTITION BY user_key
    ORDER BY
        total_items_purchased DESC,
        department_id
)
```

Rank interpretation:

| Rank | Meaning |
|---:|---|
| 1 | Highest historical department purchase volume |
| 2 | Second-highest purchase volume |
| 3 | Third-highest purchase volume |
| 4+ | Remaining departments |

Department ID provides a deterministic tie-breaker when purchase volumes are equal.

**Important:** This ranking represents historical purchase volume, not declared customer preference, spending, brand loyalty, or predicted future intent.

## 5. Indexing Strategy

Three indexes were created to support common analytical access patterns.

| Index | Indexed Columns | Purpose |
|---|---|---|
| `idx_customer_department_affinity_user_department` | `(user_key, department_id)` UNIQUE | Customer-department lookup and uniqueness |
| `idx_customer_department_affinity_preference` | `(user_key, department_preference_rank)` | Customer preference retrieval |
| `idx_customer_department_affinity_department_volume` | `(department_id, total_items_purchased DESC)` | Department-level purchase-volume ranking |

### Why These Indexes Matter

**Customer lookup**

Supports retrieving department-level metrics for a specific customer.

**Preference lookup**

Supports retrieving a customer's highest-ranked departments without repeatedly calculating rankings.

**Department volume lookup**

Supports retrieving the highest-volume customer-department records within a department.

The indexes are designed around the expected analytical query patterns rather than adding indexes indiscriminately.

## 6. Business Intelligence Findings

The following findings were calculated from the completed materialized view.

### 6.1 Department-Level Purchasing Performance

| Department | Unique Customers | Items Purchased | Avg. Customer Share | Reorder Rate |
|---|---:|---:|---:|---:|
| Produce | 193,237 | 9,479,291 | 29.77% | 64.99% |
| Dairy Eggs | 190,565 | 5,414,016 | 16.91% | 67.00% |
| Snacks | 174,219 | 2,887,550 | 10.54% | 57.42% |
| Beverages | 172,795 | 2,690,129 | 11.55% | 65.35% |
| Frozen | 163,233 | 2,236,432 | 9.00% | 54.19% |
| Pantry | 172,755 | 1,875,577 | 7.24% | 34.67% |

*Average customer share is the average of customer-level department purchase shares, not the department's share of all items.*

**Business observations:**

- Produce has the largest purchase volume and customer reach.
- Dairy Eggs has the highest reorder rate among departments shown.
- Beverages also demonstrates strong repeat-purchase behavior.
- Pantry has a comparatively low reorder rate, indicating a different purchasing pattern from frequently replenished categories.

### 6.2 Customer Department Preferences

The highest-ranked department for each customer was extracted using `department_preference_rank = 1`.

| Preferred Department | Customers | Customer Share |
|---|---:|---:|
| Produce | 119,942 | 58.17% |
| Dairy Eggs | 29,959 | 14.53% |
| Beverages | 17,166 | 8.32% |
| Snacks | 12,121 | 5.88% |
| Frozen | 11,069 | 5.37% |

**Key findings:**

- Produce is the top historical department for 58.17% of customers.
- The top three departments account for 81.02% of customers' first-ranked department preferences.
- Produce leads significantly in customer-level purchasing volume.

**Business applications:**

- Department-specific promotional campaigns.
- Personalized grocery recommendations.
- Customer-level category targeting.
- Department-based product discovery.

### 6.3 Customer Department Diversity Segmentation

Customers were grouped according to the number of distinct departments in which they purchased products.

| Segment | Department Count | Customers | Customer Share |
|---|---:|---:|---:|
| Focused | 1–3 | 7,983 | 3.87% |
| Moderate | 4–7 | 34,280 | 16.62% |
| Diversified | 8–14 | 126,945 | 61.56% |
| Highly Diversified | 15–21 | 37,001 | 17.94% |

**Key findings:**

- 61.56% of customers fall into the Diversified segment.
- 17.94% purchase across 15–21 departments.
- The highly diversified segment has substantially higher observed purchase volume.

This is a descriptive association, not evidence that purchasing from more departments causes higher customer activity.

### 6.4 Customer Preference Concentration

Customers were segmented according to the purchase share of their highest-volume department.

| Segment | Top Department Share | Customers | Customer Share |
|---|---|---:|---:|
| Widely Distributed | Below 30% | 78,342 | 37.99% |
| Moderately Distributed | 30–49.99% | 91,219 | 44.24% |
| Concentrated | 50–69.99% | 28,625 | 13.88% |
| Highly Concentrated | 70% or above | 8,023 | 3.89% |

**Key findings:**

- 82.23% of customers allocate less than 50% of their purchased items to their highest-volume department.
- Only 3.89% of customers have a highly concentrated purchasing pattern.
- Most customers demonstrate purchasing activity across multiple departments rather than relying heavily on one department.

## 7. Performance Benchmark

A department-level query was benchmarked using:

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    user_key,
    department_name,
    total_items_purchased,
    department_purchase_share_pct,
    reorder_rate_pct
FROM warehouse.mv_customer_department_affinity
WHERE department_id = 4
ORDER BY total_items_purchased DESC
LIMIT 10;
```

### Observed Execution Plan

| Performance Metric | Result |
|---|---:|
| Execution Time | 1.731 ms |
| Planning Time | 7.411 ms |
| Rows Returned | 10 |
| Shared Buffers Hit | 5 |
| Shared Buffers Read | 8 |
| Index Scan | Confirmed |

**Index used:**

```text
idx_customer_department_affinity_department_volume
```

PostgreSQL selected an index scan instead of scanning and sorting the entire materialized view for this top-10 department query.

The index supports both the department filter and descending purchase-volume order.

*Execution time is an observed result from the development environment and is not a guaranteed production SLA.*

## 8. Data Quality & Validation

Validation script:

```text
sql/analytics/21_validate_customer_department_affinity.sql
```

The validation framework checks materialized view integrity, item classification, percentage boundaries, ranking integrity, customer purchase-share reconciliation, and preference uniqueness.

### Validation Results

| Validation Check | Expected Result | Actual Result |
|---|---:|---:|
| Materialized view rows | 2,232,789 | 2,232,789 |
| Unique customers | 206,209 | 206,209 |
| Departments | 21 | 21 |
| Item classification mismatches | 0 | 0 |
| Invalid percentage / ranking rows | 0 | 0 |
| Missing department names | 0 | 0 |
| Customer share mismatches | 0 | 0 |
| Customers without exactly one top department | 0 | 0 |
| Duplicate ranking positions | 0 | 0 |

### Source-to-Aggregation Reconciliation

| Metric | Source Records | Aggregated Records |
|---|---:|---:|
| Total Items | 32,434,489 | 32,434,489 |
| Reordered Items | 19,126,536 | 19,126,536 |
| First-Time Items | 13,307,953 | 13,307,953 |

All three measures reconcile exactly.

<details>
<summary>Validation summary</summary>

```text
Customer Department Affinity Validation

Total Records:                         2,232,789
Unique Customers:                        206,209
Departments:                                  21

Item Classification Mismatches:               0
Invalid Data Rows:                             0
Invalid Share Rows:                            0
Invalid Reorder Rows:                          0
Invalid Rank Rows:                             0
Missing Department Names:                      0
Customer Share Mismatches:                     0
Customers Without Exactly One Top Rank:        0
Duplicate Ranking Positions:                   0

Overall Result: PASS
```

</details>

## 9. Technical Implementation

| Component | Technology |
|---|---|
| Database | PostgreSQL 18 |
| Data Warehouse | Relational dimensional warehouse |
| Analytical Processing | SQL aggregation |
| Window Functions | `ROW_NUMBER()`, `SUM() OVER`, `COUNT() OVER` |
| Analytical Storage | Materialized View |
| Intermediate Processing | UNLOGGED staging tables |
| Indexing | B-tree indexes |
| Performance Analysis | `EXPLAIN ANALYZE`, `BUFFERS` |
| Validation | SQL-based integrity checks |

### Project SQL Files

```text
sql/
└── analytics/
    ├── 20_customer_department_affinity.sql
    └── 21_validate_customer_department_affinity.sql

docs/
└── CUSTOMER_DEPARTMENT_AFFINITY_ANALYTICS.md
```

**Execution dependency:** The materialized view creation script depends on the two previously prepared staging tables:

- `warehouse.stg_customer_department_affinity`
- `warehouse.stg_customer_department_metrics`

These staging tables must exist and be populated before executing the final materialized-view script. Their preparation is a separate pipeline stage.

## 10. Business Applications

This analytical dataset can serve as a foundation for:

**Customer Personalization**

Identify departments with the highest historical purchase share and personalize customer experiences.

**Recommendation Systems**

Combine department preferences with product affinity and basket behavior to develop more relevant product recommendations.

**Cross-Selling**

Identify customers whose purchasing activity is concentrated in particular departments and explore opportunities to introduce complementary categories.

**Customer Segmentation**

Use department diversity and preference concentration as additional behavioral features for customer segmentation.

**Machine Learning Feature Engineering**

Potential features include:

- `department_purchase_share_pct`
- `reorder_rate_pct`
- `department_preference_rank`
- `distinct_products_purchased`
- `department_orders`
- `customer_department_count`

These features can be combined with other customer-level information for future predictive modeling.

## 11. Limitations & Analytical Considerations

The following limitations are important when interpreting results:

1. **Historical purchasing behavior:** The analysis describes recorded purchasing activity and does not directly predict future customer behavior.
2. **No revenue or profit metrics:** The available dataset does not contain product prices, transaction revenue, or profit information.
3. **No calendar transaction dates:** The source does not provide actual purchase timestamps. Existing order-day and hour features should not be interpreted as calendar dates.
4. **Preference definition:** The highest-volume department is treated as the customer's top historical preference. This does not prove an explicitly stated preference.
5. **Reorder interpretation:** Reorder rate is based on the source dataset's reordered indicator.
6. **Percentage rounding:** Department purchase shares are rounded to two decimal places. Consequently, customer-level shares can total slightly above or below 100%.
7. **Observational analysis:** Relationships between purchase volume, department diversity, and repeat purchasing should not be interpreted as causal relationships.
8. **Staging requirements:** Rebuilding the analytical pipeline requires the intermediate staging tables to be recreated before refreshing the final materialized view.

## 12. Final Outcome

Customer Department Affinity & Preference Intelligence adds a reusable customer-level department analytics layer to the Instacart enterprise data warehouse.

The module successfully processes 32.4 million historical purchase-item records into 2.23 million customer-department records covering 206,209 customers and 21 departments.

It combines purchase-share analysis, reorder behavior, preference ranking, customer diversity segmentation, indexing, performance benchmarking, and SQL-based validation into a structured analytical pipeline.

**Module 08 delivers a validated foundation for customer personalization, category intelligence, behavioral segmentation, and future machine learning feature development.**

---

<p align="center">

  **Built with PostgreSQL 18 · Enterprise Data Warehouse Analytics**

  *Part of the SQL Instacart Enterprise Data Platform*

</p>