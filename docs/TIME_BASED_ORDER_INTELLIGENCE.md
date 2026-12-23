# Time-Based Order & Activity Intelligence

<p align="center">

  **Instacart Enterprise Data Platform**

  *Day-of-Week Analytics · Hourly Demand Patterns · Order Timing Intelligence*

</p>

---

## 1. Overview

This module analyzes ordering activity across the day of the week and hour of the day using the Instacart dataset.

It transforms raw order timing attributes into an analytical structure that enables business stakeholders and data analysts to investigate:

- Which days generate the highest ordering activity?
- Which hours experience the greatest order volume?
- How does hourly ordering activity vary across different days?
- What percentage of a day's orders occurs within each hour?
- Which day-hour combinations represent peak ordering periods?

The analysis uses PostgreSQL materialized views to provide a reusable, dashboard-ready analytical dataset.

## 2. Business Objectives

The primary objective is to convert transactional ordering patterns into actionable operational intelligence.

| Business Question | Analytical Output |
|---|---|
| Which day is busiest? | Day-of-week order distribution |
| Which hour is busiest? | Hourly order distribution |
| When is ordering activity highest? | Day-hour ranking |
| How does each day distribute across hours? | Within-day percentage |
| What share of all orders occurs in each time slot? | Global order percentage |

**Potential business applications:**

- Operational capacity planning
- Workforce scheduling
- Demand pattern analysis
- Order processing resource allocation
- Time-based operational planning

These are potential applications of observed ordering patterns, not causal conclusions.

## 3. Data Architecture

The analysis uses two warehouse tables:

| Source | Purpose |
|---|---|
| `warehouse.fact_order` | Transaction-level order records and timing attributes |
| `warehouse.dim_time` | Hour dimension and time-period classification |

### Relevant source columns

**Fact Order**
- `order_id`
- `order_dow`
- `time_key`
- `order_number`
- `days_since_prior_order`
- `eval_set`

**Time Dimension**
- `time_key`
- `hour_24`
- `hour_label`
- `time_period`

### Day-of-week mapping

| Value | Day |
|---:|---|
| 0 | Sunday |
| 1 | Monday |
| 2 | Tuesday |
| 3 | Wednesday |
| 4 | Thursday |
| 5 | Friday |
| 6 | Saturday |

### Time-period classification

| Period | Hours |
|---|---|
| Night | 00:00–04:00, 21:00–23:00 |
| Morning | 05:00–11:00 |
| Afternoon | 12:00–16:00 |
| Evening | 17:00–20:00 |

## 4. Analytical Data Model

**Materialized View:** `warehouse.mv_day_hour_order_intelligence`

The model generates a complete day-hour grid using:

- 7 days
- 24 hours
- 168 total combinations

A `CROSS JOIN` between the day and hour dimensions guarantees that every combination is represented.

The aggregated order distribution is then attached using a `LEFT JOIN`. Missing combinations are represented with zero orders.

### Output schema

| Column | Description |
|---|---|
| `order_dow` | Numeric day identifier |
| `day_name` | Day name |
| `time_key` | Hour dimension key |
| `hour_24` | 24-hour numeric value |
| `hour_label` | Formatted hour label |
| `time_period` | Night, Morning, Afternoon, Evening |
| `total_orders` | Number of orders in the combination |
| `order_percentage` | Percentage of all orders |
| `percentage_within_day` | Percentage of that day's orders |

### Analytical metrics

**Global Order Percentage**

Percentage of total platform orders occurring in a particular day-hour combination.

\[
\text{Order Percentage} =
\frac{\text{Combination Orders}}{\text{All Orders}}\times100
\]

**Within-Day Percentage**

Percentage of a day's total orders occurring in a particular hour.

\[
\text{Within-Day Percentage} =
\frac{\text{Hourly Orders}}{\text{Daily Orders}}\times100
\]

## 5. Key Analytical Findings

### Dataset scale

| Metric | Result |
|---|---:|
| Total source orders | 3,421,083 |
| Distinct days | 7 |
| Distinct hours | 24 |
| Day-hour combinations | 168 |
| Duplicate combinations | 0 |

### Day-of-week performance

| Day | Orders | Share |
|---|---:|---:|
| Sunday | 600,905 | 17.56% |
| Monday | 587,478 | 17.17% |
| Tuesday | 467,260 | 13.66% |
| Wednesday | 436,972 | 12.77% |
| Thursday | 426,339 | 12.46% |
| Friday | 453,368 | 13.25% |
| Saturday | 448,761 | 13.12% |

**Insights:**

- Sunday is the busiest day.
- Monday ranks second.
- Sunday and Monday collectively account for approximately 34.74% of all orders.
- Thursday has the lowest ordering activity.

### Hourly ordering patterns

| Hour | Orders |
|---|---:|
| 09:00 | 257,812 |
| 10:00 | 288,418 |
| 11:00 | 284,728 |
| 12:00 | 272,841 |
| 13:00 | 277,999 |
| 14:00 | 283,042 |
| 15:00 | 283,639 |
| 16:00 | 272,553 |

**Insights:**

- 10:00 is the busiest hour overall, with 288,418 orders.
- 03:00 is the least active hour, with 5,474 orders.
- The 09:00–16:00 period represents a major concentration of ordering activity.

### Peak day-hour combinations

| Day | Hour | Orders | Within-Day Share |
|---|---|---:|---:|
| Monday | 10:00 | 55,671 | 9.48% |
| Sunday | 14:00 | 54,552 | 9.08% |
| Sunday | 15:00 | 53,954 | 8.98% |
| Sunday | 13:00 | 53,849 | 8.96% |
| Monday | 09:00 | 51,908 | 8.84% |
| Monday | 11:00 | 51,584 | 8.78% |
| Sunday | 12:00 | 51,443 | 8.56% |
| Sunday | 11:00 | 51,035 | 8.49% |
| Sunday | 16:00 | 49,463 | 8.23% |
| Sunday | 10:00 | 48,465 | 8.07% |

**Business interpretation:**

Monday at 10:00 represents the strongest observed day-hour combination.

Sunday has particularly strong activity throughout the afternoon, suggesting that operational planning should account for different hourly demand patterns across days.

These patterns describe historical observations in the dataset and should not be interpreted as forecasts.

## 6. Data Quality & Validation

Validation script:

`sql/analytics/17_validate_day_hour_order_intelligence.sql`

**Automated validation results: 9/9 PASS**

| Test | Result |
|---|---|
| Day-hour row count | PASS |
| Distinct days | PASS |
| Distinct hours | PASS |
| Duplicate day-hour keys | PASS |
| Total order reconciliation | PASS |
| Daily order reconciliation | PASS |
| Global percentage validation | PASS |
| Within-day percentage validation | PASS |
| Metric range validation | PASS |

### Reconciliation results

| Check | Actual Result |
|---|---:|
| Materialized view orders | 3,421,083 |
| Source fact orders | 3,421,083 |
| Global percentage total | 99.9998% |
| Daily reconciliation mismatches | 0 |
| Invalid metric rows | 0 |

Minor percentage differences at the daily level are caused by rounding to two decimal places.

## 7. Performance Optimization

The analytical model is implemented as a materialized view to avoid repeating the underlying aggregation for every dashboard query.

### Index strategy

| Index | Purpose |
|---|---|
| `idx_mv_day_hour_order_key` | Unique day-hour combination |
| `idx_mv_day_hour_day` | Day-based filtering |
| `idx_mv_day_hour_orders` | Order-volume ranking |

### Execution benchmark

Tested using:

`EXPLAIN (ANALYZE, BUFFERS)`

Dashboard-style analytical query:

```sql
SELECT
    day_name,
    hour_label,
    time_period,
    total_orders,
    order_percentage,
    percentage_within_day
FROM warehouse.mv_day_hour_order_intelligence
ORDER BY order_dow, hour_24;
```

**Measured performance**

| Metric | Result |
|---|---:|
| Execution time | 0.490 ms |
| Planning time | 5.566 ms |
| Rows returned | 168 |
| Shared buffer hits | 8 |
| Sort method | Quicksort |
| Sort memory | 36 KB |
| Scan method | Sequential Scan |

The PostgreSQL query planner selected a sequential scan because the materialized view contains only 168 rows.

This is an appropriate execution strategy for such a small analytical dataset. Index usage is not inherently better than sequential scanning.

*Benchmark results represent one execution and can vary depending on hardware, cache state, and database conditions.*

## 8. SQL Implementation Files

| File | Responsibility |
|---|---|
| `16_day_hour_order_intelligence.sql` | Creates day-hour materialized view and indexes |
| `17_validate_day_hour_order_intelligence.sql` | Executes automated data quality checks |

## 9. Limitations & Analytical Considerations

- The dataset provides day-of-week and hour-of-day attributes, not actual calendar transaction dates.
- No revenue, product pricing, or profit values are available in this dataset.
- Results describe order frequency, not monetary sales performance.
- Historical ordering patterns do not establish causation.
- The analysis is descriptive, not a demand forecasting model.
- Materialized views require refresh procedures when underlying source data changes.

## 10. Refresh Strategy

When source data is updated, the materialized view can be refreshed using:

```sql
REFRESH MATERIALIZED VIEW
warehouse.mv_day_hour_order_intelligence;
```

The refresh should be included in the warehouse's scheduled data pipeline.

For concurrent refresh, PostgreSQL requires a suitable unique index, which this model already provides on `(order_dow, time_key)`.

## 11. Skills Demonstrated

- Advanced PostgreSQL
- Analytical SQL
- Common Table Expressions (CTEs)
- Window Functions
- Cross Joins and Left Joins
- Conditional Aggregation
- Materialized Views
- Database Indexing
- Data Reconciliation
- Automated SQL Validation
- Query Performance Benchmarking
- Business Intelligence Analytics
- Analytical Data Modeling

---

**Module Status: Completed**

*Enterprise Instacart Data Platform — Time-Based & Order Timing Intelligence*