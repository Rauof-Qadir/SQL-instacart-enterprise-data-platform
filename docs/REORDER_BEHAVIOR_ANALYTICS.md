
# 🔁 Reorder Behavior Analytics

<p align="center">

  ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
  ![SQL](https://img.shields.io/badge/SQL-Analytics-4479A1?style=for-the-badge&logo=databricks&logoColor=white)
  ![Data Warehouse](https://img.shields.io/badge/Data_Warehouse-Analytics-8A2BE2?style=for-the-badge)
  ![Validation](https://img.shields.io/badge/Validation-7%2F7_PASS-2EA44F?style=for-the-badge)
  ![Performance](https://img.shields.io/badge/Query_Performance-0.287_ms-success?style=for-the-badge)

</p>

<p align="center">
  <strong>Enterprise-level customer reorder intelligence built on PostgreSQL.</strong>
  <br/>
  An analytical layer designed to understand repeat purchasing behavior,
  customer order progression, and product repurchase patterns.
</p>

---

## 📌 1. Overview

The Reorder Behavior Analytics module analyzes how purchasing behavior changes as customers progress through their order history.

It transforms more than **33.8 million order-item records** into a compact analytical dataset that supports:

- Customer reorder behavior analysis.
- First-time versus repeat product purchases.
- Order sequence analysis.
- Average basket size measurement.
- Reorder rate monitoring.
- Prior versus train evaluation-set comparisons.

The module uses a PostgreSQL view and a materialized view to separate analytical logic from frequently accessed reporting data.

---

## 🏗️ 2. Architecture

```text
          DATA WAREHOUSE
                 |
        +--------+--------+
        |                 |
    FACT_ORDER      FACT_ORDER_ITEM
    3.42M Orders     33.82M Items
        |                 |
        |          Aggregate by Order
        |                 |
        +--------+--------+
                 |
          SQL Analytical View
                 |
     v_reorder_behavior
                 |
          MATERIALIZATION
                 |
     mv_reorder_behavior
                 |
          Unique Index
                 |
   idx_mv_reorder_behavior_sequence
                 |
        VALIDATED ANALYTICS
                 |
       Business Intelligence
```

### Data sources

| Source | Records | Purpose |
|---|---:|---|
| `warehouse.fact_order` | 3,421,083 | Order sequence and customer timing |
| `warehouse.fact_order_item` | 33,819,106 | Item-level purchase and reorder data |

### Analytical objects

| Object | Type | Purpose |
|---|---|---|
| `warehouse.v_reorder_behavior` | SQL View | Reorder aggregation logic |
| `warehouse.mv_reorder_behavior` | Materialized View | Optimized reporting dataset |
| `idx_mv_reorder_behavior_sequence` | Unique Index | Sequence and evaluation-set lookup |

---

## 📊 3. Key Business Metrics

The materialized view contains **196 analytical groups** across order sequences and evaluation sets.

| Metric | Value |
|---|---:|
| Total items purchased | 33,819,106 |
| Reordered items | 19,955,360 |
| First-time items | 13,863,746 |
| Overall reorder rate | 59.01% |
| Analytical groups | 196 |

### Purchase classification

| Purchase Type | Items | Share |
|---|---:|---:|
| Reordered | 19,955,360 | 59.01% |
| First-time | 13,863,746 | 40.99% |
| **Total** | **33,819,106** | **100%** |

---

## 📈 4. Business Insights

### 4.1 Reorder Rate Increases with Order History

Observed prior-set results demonstrate a strong increase in repeat purchasing as order sequence advances.

| Order Sequence | Reorder Rate |
|---|---:|
| 1 | 0.00% |
| 2 | 27.24% |
| 3 | 38.63% |
| 5 | 50.74% |
| 10 | 63.66% |
| 17 | 71.55% |

**Business interpretation:**

Customers increasingly purchase products they have bought before as their order history grows.

This behavior can support customer retention analysis, replenishment strategies, and repeat-purchase recommendations.

### 4.2 Stable Basket Size

The observed average basket size remains approximately 10 items per order across many early order sequences.

This provides a useful baseline for understanding purchasing frequency and basket composition.

### 4.3 Prior vs Train Comparison

The analytical model preserves `eval_set` as a separate dimension.

This allows analysts to compare purchasing behavior between prior and train records without mixing evaluation populations.

---

## ✅ 5. Data Quality & Validation

The validation framework checks analytical integrity against the original warehouse fact table.

| Validation | Expected Result | Status |
|---|---:|---|
| Materialized view row count | 196 | PASS |
| Duplicate sequence keys | 0 | PASS |
| Total item reconciliation | 33,819,106 | PASS |
| Reordered item reconciliation | 19,955,360 | PASS |
| First-time item reconciliation | 13,863,746 | PASS |
| Reorder rate range | 0–100% | PASS |
| Item classification reconciliation | 33,819,106 | PASS |

<p align="center">
  <strong>7 / 7 Validation Checks Passed</strong>
  <br/>
  ![Validation](https://img.shields.io/badge/Data_Quality-100%25_PASS-2EA44F?style=flat-square)
</p>

### Validation script

```text
sql/
└── analytics/
    └── 08_validate_reorder_behavior.sql
```

---

## ⚡ 6. Query Performance Benchmark

The materialized view was benchmarked using PostgreSQL:

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM warehouse.mv_reorder_behavior
ORDER BY order_number, eval_set;
```

### Benchmark results

| Performance Metric | Measured Result |
|---|---:|
| Execution Time | **0.287 ms** |
| Planning Time | 3.259 ms |
| Rows Returned | 196 |
| Sort Method | Quicksort |
| Sort Memory | 40 KB |
| Shared Buffers Hit | 10 |

### Execution plan

```text
Sort
  Sort Key: order_number, eval_set
  Sort Method: quicksort
  Memory: 40kB
  -> Seq Scan on mv_reorder_behavior
       actual rows=196
       Buffers: shared hit=4

Execution Time: 0.287 ms
```

**Performance interpretation:**

- The materialized view avoids repeating the original large fact-table aggregation for reporting queries.
- PostgreSQL efficiently scans the compact 196-row result.
- Sequential scanning is appropriate for this small reporting dataset.
- The benchmark represents one execution and is dependent on database cache, hardware, and workload conditions.

---

## 🧠 7. Technical Implementation

### Order-level aggregation

The analytical pipeline first aggregates item-level records by `order_id`.

It calculates:

- Total items per order.
- Reordered items per order.
- First-time items per order.

These results are then joined with order sequence information and aggregated by:

```sql
GROUP BY
    fo.order_number,
    fo.eval_set;
```

### Core formulas

**Reorder Rate**

```sql
100.0 * reordered_items
/ NULLIF(total_items_purchased, 0)
```

**First-Time Items**

```sql
total_items_purchased - reordered_items
```

**Average Items per Order**

```sql
total_items_purchased
/ NULLIF(total_orders, 0)
```

**Average Days Since Prior Order**

```sql
AVG(days_since_prior_order)
```

---

## 📂 8. Project Files

```text
sql/
└── analytics/
    ├── 06_reorder_behavior_view.sql
    ├── 07_reorder_behavior_materialized_view.sql
    └── 08_validate_reorder_behavior.sql

docs/
└── REORDER_BEHAVIOR_ANALYTICS.md
```

---

## ⚠️ 9. Analytical Considerations

- The reorder rate measures item-level repeat purchasing, not customer retention directly.
- `reordered = 1` indicates a product was previously purchased by that customer.
- `order_number` represents the customer's order sequence.
- `days_since_prior_order` represents the gap from the previous order.
- First orders naturally have no previous-order gap.
- The Instacart dataset does not provide actual transaction prices or revenue; this module therefore focuses on purchase behavior rather than financial performance.
- Product lines are available for prior and train partitions. Test orders without corresponding item records are excluded from this item-based aggregation.
- Materialized views require refreshing when their underlying source data changes.

---

## 🚀 10. Business Applications

This analytical layer can support:

| Application | Business Value |
|---|---|
| Replenishment Analysis | Identify repeat-purchase patterns |
| Customer Segmentation | Understand purchasing maturity |
| Recommendation Systems | Identify products suitable for repurchase |
| Retention Analytics | Explore repeat-purchase behavior |
| Demand Planning | Understand recurring product demand |

---

<p align="center">

  **Built with PostgreSQL | Enterprise Data Engineering | Business Analytics**

  <sub>Part of the Instacart Enterprise Data Platform portfolio project.</sub>

</p>
