
# Customer Behavior Intelligence

<p align="center">
  <strong>Enterprise Instacart Data Platform</strong><br/>
  Customer Segmentation • Purchase Frequency • Reorder Patterns • SQL Analytics
</p>

<p align="center">
  <img src="https://img.shields.io/badge/SQL-PostgreSQL_18-4169E1?logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/Analytics-Customer_Intelligence-0A7EA4" />
  <img src="https://img.shields.io/badge/Materialized_View-Implemented-success" />
  <img src="https://img.shields.io/badge/Validation-11%2F11_PASS-brightgreen" />
  <img src="https://img.shields.io/badge/Performance-163_ms-blue" />
</p>

---

## 1. Overview

The Customer Behavior Intelligence module transforms historical Instacart order records into customer-level analytical metrics.

It provides a structured view of customer purchasing frequency, historical ordering patterns, average reorder intervals, and frequency-based customer segmentation.

The module uses PostgreSQL analytical views and materialized views to support efficient customer intelligence queries.

### Key Capabilities

- Customer-level historical order aggregation.
- Purchase frequency analysis.
- Average days between prior orders.
- Ordering weekday diversity.
- Customer segmentation using historical order frequency.
- Automated data quality validation.
- Materialized view indexing and query performance benchmarking.

---

## 2. Data Architecture

```text
warehouse.dim_user
        |
        |
warehouse.fact_order
        |
        v
Customer Metrics Aggregation
        |
        v
v_customer_behavior
        |
        v
mv_customer_behavior
        |
        +-------------------------+
        |                         |
        v                         v
 Customer Key Index       Segment Index
        |
        v
 Customer Intelligence
```

### Source Tables

| Source | Purpose |
|---|---|
| `warehouse.dim_user` | Customer dimension |
| `warehouse.fact_order` | Historical and evaluation order records |

### Analytical Objects

| Object | Type | Purpose |
|---|---|---|
| `v_customer_behavior` | SQL View | Customer-level metric calculations |
| `mv_customer_behavior` | Materialized View | Persisted customer analytics |
| `idx_mv_customer_behavior_user_key` | Unique Index | Customer-level lookup |
| `idx_mv_customer_behavior_segment` | B-tree Index | Segment filtering |

---

## 3. Customer Intelligence KPIs

<details>
<summary><strong>Customer-level metrics</strong></summary>

| Metric | Description |
|---|---|
| Prior Orders | Number of historical prior orders |
| Train Orders | Number of train evaluation records |
| Test Orders | Number of test evaluation records |
| First Prior Order | Earliest observed historical order sequence |
| Last Prior Order | Latest observed historical order sequence |
| Average Order Gap | Average days between observed prior orders |
| Active Ordering Days | Distinct weekdays on which the customer ordered |
| Customer Segment | Frequency-based customer classification |

</details>

### Dataset Coverage

| Metric | Value |
|---|---:|
| Total Customers | 206,209 |
| Historical Prior Orders | 3,214,874 |
| Train Evaluation Orders | 131,209 |
| Test Evaluation Orders | 75,000 |
| Customer Segments | 4 |

---

## 4. Customer Segmentation

Customers are classified into four groups using historical prior-order frequency.

Thresholds were selected using the observed distribution of customer order counts.

| Segment | Prior Orders | Customers | Share |
|---|---:|---:|---:|
| Low Frequency | 3–5 | 59,741 | 28.97% |
| Regular | 6–19 | 95,737 | 46.43% |
| Loyal | 20–36 | 30,087 | 14.59% |
| Power Customers | 37+ | 20,644 | 10.01% |
| **Total** | | **206,209** | **100%** |

### Segment Distribution

```text
Regular          46.43%  ███████████████████████
Low Frequency    28.97%  ██████████████
Loyal            14.59%  ███████
Power Customers  10.01%  █████
```

### Segment Behavior

| Segment | Avg. Prior Orders | Avg. Order Gap |
|---|---:|---:|
| Low Frequency | 3.87 | 19.29 days |
| Regular | 10.71 | 16.00 days |
| Loyal | 26.41 | 10.68 days |
| Power Customers | 56.39 | 6.34 days |

### Business Insights

**1. Regular Customers Represent the Largest Segment**

46.43% of observed customers belong to the Regular segment, making it the largest group.

**2. Power Customers Demonstrate Frequent Purchasing**

Power Customers average 56.39 historical orders, with an average observed order gap of 6.34 days.

**3. Ordering Frequency Increases Across Segments**

Average historical order frequency rises progressively from Low Frequency to Power Customers.

**4. Potential Retention Opportunities**

The Low Frequency segment represents 28.97% of customers and may be useful for investigating customer engagement and retention strategies.

These observations describe purchasing frequency, not customer spending or profitability.

---

## 5. SQL Implementation

### Customer-Level Aggregation

The analytical view uses PostgreSQL conditional aggregation.

Example:

```sql
COUNT(*) FILTER (
    WHERE eval_set = 'prior'
) AS prior_orders
```

This isolates historical prior orders from train and test evaluation records.

### Average Ordering Interval

```sql
ROUND(
    AVG(days_since_prior_order)
        FILTER (WHERE eval_set = 'prior'),
    2
) AS avg_days_between_prior_orders
```

PostgreSQL AVG ignores NULL values, so the average represents available historical order-gap observations.

### Segmentation Logic

```sql
CASE
    WHEN prior_orders BETWEEN 3 AND 5
        THEN 'Low Frequency'

    WHEN prior_orders BETWEEN 6 AND 19
        THEN 'Regular'

    WHEN prior_orders BETWEEN 20 AND 36
        THEN 'Loyal'

    WHEN prior_orders >= 37
        THEN 'Power Customers'

    ELSE 'Unclassified'
END
```

---

## 6. Materialized View Optimization

The customer-level analytical results are persisted in:

`warehouse.mv_customer_behavior`

### Index Strategy

| Index | Indexed Column | Purpose |
|---|---|---|
| `idx_mv_customer_behavior_user_key` | `user_key` | Unique customer lookup |
| `idx_mv_customer_behavior_segment` | `customer_segment` | Segment filtering |

The materialized view avoids recalculating customer-level metrics from the full fact table for every analytical query.

**Refresh consideration:** Materialized views do not automatically refresh when their underlying tables change. Refresh them after upstream data updates.

---

## 7. Data Quality & Validation

Automated validation script:

`sql/analytics/11_validate_customer_behavior.sql`

### Validation Results

<details>
<summary><strong>11 validation checks — all passed</strong></summary>

| Validation | Actual | Expected | Status |
|---|---:|---:|---|
| Customer Row Count | 206,209 | 206,209 | PASS |
| Unique Customer Keys | 206,209 | 206,209 | PASS |
| Duplicate Customer Keys | 0 | 0 | PASS |
| Prior Order Reconciliation | 3,214,874 | 3,214,874 | PASS |
| Train Order Reconciliation | 131,209 | 131,209 | PASS |
| Test Order Reconciliation | 75,000 | 75,000 | PASS |
| Unclassified Customers | 0 | 0 | PASS |
| Customer Segment Count | 4 | 4 | PASS |
| Invalid Average Order Gaps | 0 | 0 | PASS |
| Invalid Active Ordering Days | 0 | 0 | PASS |
| Segmentation Rule Errors | 0 | 0 | PASS |

</details>

**Validation outcome: 11/11 PASS**

The checks verify customer coverage, uniqueness, order reconciliation, segmentation rules, and metric validity.

---

## 8. Query Performance Benchmark

Benchmark query:

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(prior_orders), 2) AS avg_prior_orders
FROM warehouse.mv_customer_behavior
GROUP BY customer_segment
ORDER BY total_customers DESC;
```

### Measured Results

| Performance Metric | Result |
|---|---:|
| Execution Time | 163.268 ms |
| Planning Time | 4.962 ms |
| Shared Buffers Hit | 2,443 |
| Customers Scanned | 206,209 |
| Result Groups | 4 |
| Parallel Workers Launched | 1 |
| Sort Method | Quicksort |
| Hash Aggregate Batches | 1 |

### Execution Strategy

PostgreSQL selected:

1. Parallel Sequential Scan.
2. Partial Hash Aggregate.
3. Finalize Group Aggregate.
4. Sort by customer count.

The sequential scan is appropriate for this full-table aggregation because the query needs to process all customers.

**Benchmark note:** Results represent one execution and depend on hardware, PostgreSQL configuration, and cache state.

---

## 9. Data Limitations & Analytical Assumptions

- Segmentation is based exclusively on observed historical order frequency.
- Customer spending, revenue, profit, and monetary lifetime value cannot be calculated from this dataset.
- The dataset does not provide complete lifetime purchasing history.
- Train and test records are evaluation-set orders and are kept separate from historical prior-order counts.
- Test orders have no corresponding product-item records in the supplied dataset.
- `order_dow` represents weekday information, not a real calendar transaction date.
- Average order gaps are calculated from available non-null historical intervals.
- Segment labels describe frequency groups and should not be interpreted as verified monetary loyalty.

---

## 10. Project Files

| File | Description |
|---|---|
| `09_customer_behavior_view.sql` | Customer analytical view |
| `10_customer_behavior_materialized_view.sql` | Materialized view and indexes |
| `11_validate_customer_behavior.sql` | Automated validation |
| `CUSTOMER_BEHAVIOR_ANALYTICS.md` | Technical documentation |

---

## 11. Business Applications

This analytical module can support:

- Customer frequency segmentation.
- Retention opportunity analysis.
- Customer engagement monitoring.
- Historical purchase behavior analysis.
- Customer-level feature generation for machine learning.
- Downstream customer recommendation and forecasting workflows.

---

<p align="center">
  <strong>Customer Behavior Intelligence</strong><br/>
  Built with PostgreSQL 18 · Enterprise SQL Analytics
</p>
