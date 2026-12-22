
# PostgreSQL Warehouse Performance Benchmark

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18.6-336791?logo=postgresql&logoColor=white)
![Benchmark](https://img.shields.io/badge/EXPLAIN%20ANALYZE-Completed-success)
![Dataset](https://img.shields.io/badge/Order%20Items-33.8M-blue)

## 1. Overview

This benchmark evaluates the query execution performance of the
Instacart Enterprise Data Warehouse using PostgreSQL EXPLAIN ANALYZE.

### Warehouse Scale

| Component | Records |
|---|---:|
| Product Dimension | 49,688 |
| User Dimension | 206,209 |
| Time Dimension | 24 |
| Order Fact | 3,421,083 |
| Order Item Fact | 33,819,106 |

## 2. Benchmark Results

| Benchmark | Execution Time |
|---|---:|
| User-Level Order Analysis | 12.315 ms |
| Hourly Order Analysis | 369.130 ms |
| Product-Level Analysis | 54.125 ms |
| Multi-Dimensional Fact Join | 39.556 sec |

## 3. Query Execution Strategies

| Query | PostgreSQL Execution Strategy |
|---|---|
| User Analysis | Index Only Scan |
| Hourly Analysis | Parallel Index Only Scan |
| Product Analysis | Bitmap Index Scan |
| Multi-Dimensional Join | Parallel Sequential Scan + Hash Join |

## 4. Index Utilization

The benchmark confirmed utilization of:

- idx_fact_order_user_key
- idx_fact_order_time_key
- idx_fact_order_item_product_key

PostgreSQL selected different execution strategies depending on
the estimated cost and amount of data being processed.

## 5. Large-Scale Join Analysis

The multi-dimensional analytical query joined:

- fact_order_item
- fact_order
- dim_product
- dim_time

Execution characteristics:

- Parallel query execution enabled.
- Parallel Hash Join used for large fact-table joins.
- Sequential scans used on large fact tables.
- Temporary disk reads and writes occurred during execution.
- Final aggregation returned four grouped records.

Execution Time: 39,556.359 ms

## 6. Performance Observations

1. Selective user-level queries benefit from index-only scans.
2. Time-based queries benefit from parallel index scans.
3. Product-level filtering benefits from bitmap index scans.
4. Large analytical joins require substantial I/O and processing.
5. Sequential scans can be appropriate for queries accessing
   a large proportion of a table.

## 7. Benchmark Limitations

- Results represent a single benchmark execution.
- Execution times depend on hardware, cache state, memory,
  disk performance and PostgreSQL configuration.
- No before-and-after index comparison has been performed.
- These results should not be interpreted as universal
  performance guarantees.

## 8. Conclusion

The warehouse successfully executed selective analytical
queries using indexes and processed a large multi-dimensional
join across millions of records.

EXPLAIN ANALYZE provided evidence of index utilization,
parallel execution, hash joins and query execution costs.

The benchmark establishes an initial performance baseline
for future warehouse optimization.
