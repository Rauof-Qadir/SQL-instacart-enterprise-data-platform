# Customer Purchase Interval & Retention Intelligence

<p align="center">
  **Instacart Enterprise Data Platform**

  *Customer Behavior Analytics | PostgreSQL | Advanced SQL*
</p>

---

## 1. Project Overview

The Customer Purchase Interval Intelligence module analyzes historical customer ordering patterns to understand purchasing frequency, repeat-order intervals, and behavioral consistency.

Built on PostgreSQL, this analytical layer transforms millions of historical order records into a customer-level intelligence model containing purchase-cycle metrics, statistical interval measurements, and behavioral segments.

The solution enables analysts and business stakeholders to understand **when customers typically reorder and how consistently they follow their purchasing patterns.**

### Key Capabilities

- Customer-level purchase interval analysis.
- Average and median reorder interval calculations.
- Purchase interval variability using population standard deviation.
- Purchase-cycle segmentation.
- Customer ordering consistency classification.
- Materialized view optimization and indexing.
- Automated data validation and source reconciliation.

---

## 2. Business Objectives

The module addresses the following business questions:

1. How frequently do customers place repeat orders?
2. What is the typical number of days between purchases?
3. Which customers demonstrate frequent or infrequent purchasing patterns?
4. How consistent are customers' purchase intervals?
5. How many customers exhibit highly variable ordering behavior?
6. Can customer-level analytical metrics be reconciled with the existing customer behavior model?

### Business Applications

| Business Area | Potential Application |
|---|---|
| Customer Analytics | Understand purchasing behavior |
| CRM Strategy | Identify customer engagement segments |
| Marketing | Design frequency-based campaigns |
| Retention Analysis | Monitor changes in ordering patterns |
| Demand Planning | Understand repeat-order cycles |
| Customer Segmentation | Group customers by frequency and consistency |

*These are potential applications of descriptive analytics, not evidence of campaign impact or predictive churn performance.*

---

## 3. Data Architecture

The analytical model uses the existing enterprise warehouse.

```text
                 DATA WAREHOUSE
                       |
                       v
             warehouse.fact_order
                       |
                       v
              Filter: eval_set
                  = 'prior'
                       |
                       v
             Customer-Level Aggregation
                       |
          +------------+------------+
          |            |            |
          v            v            v
       Average       Median      Standard
       Interval     Interval    Deviation
          |            |            |
          +------------+------------+
                       |
                       v
               Customer Profiling
                       |
             +---------+---------+
             |                   |
             v                   v
        Purchase-Cycle      Interval-
         Segmentation       Consistency
                            Segmentation
             |                   |
             +---------+---------+
                       |
                       v
       mv_customer_purchase_interval
                       |
                       v
              Analytical Queries
```

### Source Data

**Source table:** `warehouse.fact_order`

Relevant columns:

| Column | Description |
|---|---|
| `user_key` | Warehouse customer identifier |
| `order_number` | Customer's order sequence |
| `days_since_prior_order` | Days since previous order |
| `eval_set` | Dataset partition |

**Historical scope:** Only `eval_set = 'prior'` is used to calculate purchase intervals.

The train and test partitions are excluded from this historical interval model.

---

## 4. Analytical Methodology

### 4.1 Customer-Level Aggregation

Each customer receives one analytical record.

The model calculates:

| Metric | Calculation |
|---|---|
| Prior Orders | Total historical prior orders |
| Recorded Intervals | Count of non-NULL purchase intervals |
| Average Interval | Mean of recorded intervals |
| Median Interval | 50th percentile of recorded intervals |
| Minimum Interval | Shortest recorded interval |
| Maximum Interval | Longest recorded interval |
| Interval Standard Deviation | Population standard deviation |

### 4.2 Important Data Treatment

The first recorded historical order has no preceding order interval.

Therefore:

- NULL intervals are excluded from interval calculations.
- NULL does not mean zero days.
- A zero-day interval is a valid observation.
- Prior order counts include the first historical order.
- Recorded interval counts exclude NULL observations.

This distinction prevents first-order records from distorting purchasing interval calculations.

### 4.3 Statistical Measures

**Average Purchase Interval**

\[
\bar{x}=\frac{\sum_{i=1}^{n}x_i}{n}
\]

**Median Purchase Interval**

The 50th percentile of a customer's recorded purchase intervals.

**Population Standard Deviation**

\[
\sigma=\sqrt{\frac{\sum_{i=1}^{n}(x_i-\bar{x})^2}{n}}
\]

Standard deviation measures how much a customer's recorded purchase intervals vary around their average.

---

## 5. Purchase-Cycle Segmentation

Customers are classified using their average purchase interval.

| Segment | Average Interval |
|---|---:|
| Same Day | 0 days |
| Very Frequent | 1–7 days |
| Frequent | 8–14 days |
| Moderate | 15–21 days |
| Infrequent | 22–30 days |

### Customer Distribution

| Segment | Customers | Share |
|---|---:|---:|
| Same Day | 24 | 0.01% |
| Very Frequent | 27,275 | 13.23% |
| Frequent | 71,246 | 34.55% |
| Moderate | 62,175 | 30.15% |
| Infrequent | 45,489 | 22.06% |
| **Total** | **206,209** | **100%** |

### Key Business Insights

- Frequent customers represent the largest segment at 34.55%.
- 22.06% of customers have an average purchase interval of 22–30 days.
- Very Frequent customers have an average interval of 5.24 days.
- The Infrequent segment has an average interval of 25.51 days.

These segments describe historical purchasing frequency rather than customer lifetime value or churn probability.

---

## 6. Purchase Interval Consistency

Purchase frequency alone does not explain how predictable a customer's purchasing behavior is.

To capture this additional dimension, the model calculates population standard deviation and classifies customers into three consistency segments.

| Segment | Standard Deviation |
|---|---:|
| Highly Consistent | 0–3 days |
| Moderately Consistent | Above 3–7 days |
| Variable | Above 7 days |

An additional `Insufficient Interval Data` category is available for cases where standard deviation cannot be calculated.

### Customer Distribution

| Segment | Customers | Share | Avg. Stddev |
|---|---:|---:|---:|
| Highly Consistent | 33,217 | 16.11% | 1.37 days |
| Moderately Consistent | 65,458 | 31.74% | 5.19 days |
| Variable | 107,534 | 52.15% | 9.29 days |
| **Total** | **206,209** | **100%** | — |

### Key Insights

- 52.15% of customers exhibit variable purchasing intervals.
- 16.11% demonstrate highly consistent purchasing patterns.
- The Variable segment has an average interval standard deviation of 9.29 days.

**Business interpretation:** A large proportion of customers do not follow a highly consistent reorder schedule. This can help inform differentiated customer engagement strategies.

---

## 7. Overall Model Performance Metrics

| Metric | Result |
|---|---:|
| Total Customers | 206,209 |
| Total Prior Orders | 3,214,874 |
| Recorded Purchase Intervals | 3,008,665 |
| Average Customer-Level Interval | 15.21 days |
| Average Customer-Level Median | 14.75 days |
| Average Customer-Level Stddev | 6.71 days |
| Minimum Customer Average Interval | 0 days |
| Maximum Customer Average Interval | 30 days |

**Metric interpretation:** The 15.21-day figure is the unweighted average of individual customer-level average intervals. It is not the overall average of every recorded order interval.

The overall average across individual recorded intervals is 10.71 days.

---

## 8. Data Validation & Reconciliation

A dedicated validation script was implemented to test the reliability of the analytical model.

**Validation file:** `sql/analytics/19_validate_customer_purchase_interval.sql`

### Validation Results

| # | Validation | Result |
|---:|---|---|
| 1 | Customer Row Count | PASS |
| 2 | Duplicate Customer Keys | PASS |
| 3 | NULL Customer Keys | PASS |
| 4 | Prior Order Reconciliation | PASS |
| 5 | Recorded Interval Reconciliation | PASS |
| 6 | NULL Interval Metrics | PASS |
| 7 | Invalid Interval Ranges | PASS |
| 8 | Purchase-Cycle Segments | PASS |
| 9 | Consistency Segments | PASS |
| 10 | Existing Model Reconciliation | PASS |

<sub>10 out of 10 automated validation checks passed.</sub>

### Source Reconciliation

| Metric | New Model | Source / Existing Model |
|---|---:|---:|
| Customers | 206,209 | 206,209 |
| Prior Orders | 3,214,874 | 3,214,874 |
| Recorded Intervals | 3,008,665 | 3,008,665 |

The new model was also reconciled against `warehouse.mv_customer_behavior`.

Results:

- Matched customers: 206,209
- Prior-order mismatches: 0
- Average-interval mismatches: 0

This confirms that the new analytical model preserves the existing customer metrics while adding more advanced statistical features.

---

## 9. Performance Optimization

The customer-level analytical model is implemented as a PostgreSQL materialized view to support efficient repeated analytical queries.

### Index Strategy

| Index | Purpose |
|---|---|
| `idx_mv_customer_purchase_interval_user` | Unique customer lookup |
| `idx_mv_customer_purchase_interval_cycle` | Purchase-cycle filtering |
| `idx_mv_customer_purchase_interval_consistency` | Consistency-segment filtering |
| `idx_mv_customer_purchase_interval_avg` | Average interval sorting |
| `idx_mv_customer_purchase_interval_segment_avg` | Composite filtering and sorting |

### Benchmark Query

The benchmark retrieves the top 20 customers from the Frequent purchase-cycle segment, ordered by average purchase interval.

**Before Composite Index**

- Execution time: 106.298 ms
- Index: `idx_mv_customer_purchase_interval_avg`
- Rows removed by filter: 107,664
- Shared buffer hits: 93,469

**After Composite Index**

- Execution time: 0.637 ms
- Index: `idx_mv_customer_purchase_interval_segment_avg`
- Rows removed by filter: 0
- Shared buffer hits: 15

### Observed Performance Improvement

| Metric | Before | After |
|---|---:|---:|
| Execution Time | 106.298 ms | 0.637 ms |
| Shared Buffer Hits | 93,469 | 15 |
| Rows Removed by Filter | 107,664 | 0 |

**Approximately 99.4% lower execution time and 167× faster in the observed benchmark runs.**

The optimized execution plan uses the composite index for both segment filtering and interval ordering.

*Benchmark results represent individual observed runs and may vary with PostgreSQL cache state, hardware, and system workload.*

---

## 10. Technical Implementation

### Technologies

- PostgreSQL 18
- SQL
- Common Table Expressions (CTEs)
- Aggregate Functions
- `PERCENTILE_CONT`
- `STDDEV_POP`
- Window Functions
- Materialized Views
- B-tree Indexing
- `EXPLAIN ANALYZE`
- Automated SQL Validation

### Project Files

| File | Responsibility |
|---|---|
| `sql/analytics/18_customer_purchase_interval_intelligence.sql` | Creates customer purchase interval materialized view and indexes |
| `sql/analytics/19_validate_customer_purchase_interval.sql` | Automated validation and reconciliation |

### Main Analytical Object

`warehouse.mv_customer_purchase_interval`

One row per customer, containing:

- Historical order counts
- Recorded interval counts
- Average and median intervals
- Minimum and maximum intervals
- Interval standard deviation
- Purchase-cycle segment
- Interval-consistency segment

---

## 11. Limitations & Assumptions

1. Analysis uses historical `prior` order records only.
2. Dataset does not provide actual calendar transaction dates.
3. Purchase intervals are limited to the dataset's recorded range of 0–30 days.
4. The model does not contain product prices, revenue, profit, or customer spending.
5. Purchase-cycle segments are rule-based descriptive classifications.
6. Interval consistency does not directly measure customer loyalty.
7. The model does not predict churn or future customer activity.
8. Historical behavior should not automatically be interpreted as future purchasing behavior.

---

## 12. Refresh Strategy

The analytical object is a materialized view.

After the underlying warehouse data changes, the view must be refreshed to incorporate new source records.

Example:

```sql
REFRESH MATERIALIZED VIEW
warehouse.mv_customer_purchase_interval;
```

For production refresh operations, consider scheduling, execution monitoring, and an appropriate refresh strategy based on data volume and reporting requirements.

---

## 13. Skills Demonstrated

This module demonstrates practical experience in:

- Enterprise data warehousing
- Customer-level analytical modeling
- Statistical feature engineering
- Behavioral segmentation
- Advanced PostgreSQL
- Materialized view design
- Data reconciliation
- Automated data quality testing
- Query-plan analysis
- Composite index optimization
- Business intelligence and analytical interpretation

---

## 14. Final Outcome

The Customer Purchase Interval Intelligence module extends the Instacart Enterprise Data Platform with a customer-level behavioral analytics layer.

**Final achievements:**

- 206,209 customer profiles analyzed.
- 3.21 million historical orders processed.
- 3.01 million recorded purchase intervals analyzed.
- Two independent behavioral segmentation dimensions implemented.
- 10/10 validation checks passed.
- Existing customer metrics reconciled successfully.
- Composite indexing reduced observed query execution time by approximately 99.4%.

**The result is a validated, performance-optimized customer analytics model built with PostgreSQL and advanced SQL techniques.**