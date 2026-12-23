# Instacart Enterprise Data Platform & Business Analytics

<p align="center">
  <strong>An Enterprise-Style PostgreSQL Data Warehouse and Advanced Grocery Analytics Platform</strong><br><br>
  <img src="https://img.shields.io/badge/PostgreSQL-18-336791?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL 18" />
  <img src="https://img.shields.io/badge/SQL-Advanced-2563EB?style=for-the-badge" alt="Advanced SQL" />
  <img src="https://img.shields.io/badge/Data_Warehouse-Enterprise-0F766E?style=for-the-badge" alt="Data Warehouse" />
  <img src="https://img.shields.io/badge/Analytics-8_Modules-7C3AED?style=for-the-badge" alt="Analytics Modules" />
  <img src="https://img.shields.io/badge/Validation-SQL_Based-16A34A?style=for-the-badge" alt="SQL Validation" />
</p>

---

## Project Overview

The **Instacart Enterprise Data Platform** is an end-to-end SQL analytics engineering project built with PostgreSQL 18.

It transforms large-scale grocery transaction data into a structured analytical warehouse and develops reusable analytics layers for product performance, customer behavior, purchasing patterns, product affinity, order timing, customer retention behavior, and department preferences.

The project demonstrates practical data engineering and analytics capabilities, including relational data modeling, dimensional warehouse design, data quality validation, materialized views, indexing strategies, query optimization, and business intelligence.

The platform processes millions of grocery purchase records and converts them into reusable analytical datasets designed to support business decisions and future machine learning applications.

## Project Highlights

| Metric | Result |
|---|---:|
| Source orders | 3,421,083 |
| Historical purchase-item records | 32,434,489 |
| Total warehouse purchase-item records | 33,819,106 |
| Unique customers | 206,209 |
| Products | 49,688 |
| Departments | 21 |
| Production warehouse tables | 8 |
| Analytics modules | 8 |
| Customer-department records | 2,232,789 |
| Customer purchase interval records | 206,209 |
| Product affinity pairs | 4,945 |
| Warehouse indexes | 11 |
| Warehouse master audit | 9/9 PASS |

## Technology Stack

| Technology | Application |
|---|---|
| PostgreSQL 18 | Relational database and analytical processing |
| SQL | Data transformation and business analytics |
| Materialized Views | Reusable analytical datasets |
| B-tree Indexes | Query performance optimization |
| Window Functions | Ranking and customer behavior analysis |
| CTEs | Modular SQL transformations |
| UNLOGGED Tables | Intermediate staging and processing |
| EXPLAIN ANALYZE | Query performance benchmarking |
| PowerShell | Local database execution and project workflow |
| Git & GitHub | Version control and project documentation |

## Data Architecture

The platform is structured as a layered PostgreSQL analytical warehouse designed for auditability, star-schema reporting, and downstream ML readiness.

```text
                    +------------------------+
                    | INSTACART SOURCE DATA  |
                    +-----------+------------+
                                |
                                v
                    +------------------------+
                    |     RAW DATA LAYER     |
                    +-----------+------------+
                                |
                                v
                    +------------------------+
                    |     STAGING / AUDIT    |
                    +-----------+------------+
                                |
                                v
                    +------------------------+
                    |  DATA QUALITY CHECKS   |
                    +-----------+------------+
                                |
                                v
                    +------------------------+
                    |  PRODUCTION WAREHOUSE  |
                    +-----+------------+-----+
                          |            |
            +-------------+            +-------------+
            v                                        v
  +-------------------+                    +-------------------+
  | DIMENSION TABLES  |                    |    FACT TABLES    |
  +---------+---------+                    +---------+---------+
            |                                        |
            +-------------+            +-------------+
                          |            |
                          v            v
                    +------------------------+
                    |    ANALYTICS LAYER     |
                    +-----+------+------+----+
                          |      |      |
        +-----------------+      |      +-----------------+
        v                        v                        v
+---------------+      +-------------------+      +---------------+
|   SQL VIEWS   |      | MATERIALIZED      |      |    INDEXES    |
|               |      | VIEWS             |      |               |
+-------+-------+      +---------+---------+      +-------+-------+
        |                        |                        |
        +-----------------+      |      +-----------------+
                                 |
                                 v
                    +------------------------+
                    | BUSINESS INTELLIGENCE  |
                    +-----------+------------+
                                |
                                v
                    +------------------------+
                    | FUTURE MACHINE ML      |
                    +------------------------+

### Production Warehouse

The production warehouse contains eight core tables.

| Table | Description |
|---|---|
| `warehouse.customers` | Customer records |
| `warehouse.orders` | Order-level records |
| `warehouse.order_items` | Product-level order records |
| `warehouse.products` | Product information |
| `warehouse.categories` | Product category information |
| `warehouse.sellers` | Seller information |
| `warehouse.payments` | Payment records |
| `warehouse.reviews` | Customer review records |

### Analytical Warehouse

The project also implements a dimensional warehouse with:

- `warehouse.dim_product`
- `warehouse.dim_user`
- `warehouse.dim_time`
- `warehouse.fact_order`
- `warehouse.fact_order_item`

The analytical warehouse contains 3,421,083 order records and 33,819,106 purchase-item records.

## Analytics Modules

The platform includes eight analytical modules.

### 01. Product Performance Intelligence

**Objective:** Analyze product-level purchasing performance.

Key capabilities:
- Product purchase volume.
- Product-level order activity.
- Product ranking.
- Reusable product performance views.
- Materialized analytical datasets.

Key result:
- 49,685 products represented in the product performance materialized view.
- Total item reconciliation: 33,819,106.

Documentation: [`PRODUCT PERFORMANCE`](docs/)

### 02. Department Performance Intelligence

**Objective:** Understand purchasing behavior across grocery departments.

Key capabilities:
- Department purchase volume.
- Customer reach.
- Department reorder rates.
- Department-level performance comparisons.

Key findings:
- Produce is the highest-volume department.
- Dairy Eggs has the strongest reorder rate among departments.

### 03. Reorder Behavior Intelligence

**Objective:** Analyze repeat purchasing patterns across order sequences.

Key capabilities:
- First-time versus reordered products.
- Reorder rates.
- Order-sequence analysis.
- Reusable reorder behavior materialized views.

Key results:
- 33,819,106 purchase items.
- 19,955,360 reordered items.
- Overall reorder rate: 59.01%.

Documentation: [`REORDER_BEHAVIOR_ANALYTICS.md`](docs/REORDER_BEHAVIOR_ANALYTICS.md)

### 04. Customer Behavior Intelligence

**Objective:** Understand customer ordering frequency and historical behavior.

Key capabilities:
- Customer order frequency.
- Customer segmentation.
- Average reorder intervals.
- Behavioral customer groups.

Key results:
- 206,209 customers analyzed.
- Four customer frequency segments.
- 46.43% of customers classified as Regular.

Documentation: [`CUSTOMER_BEHAVIOR_ANALYTICS.md`](docs/CUSTOMER_BEHAVIOR_ANALYTICS.md)

### 05. Basket & Product Affinity Intelligence

**Objective:** Discover products frequently purchased together.

Key capabilities:
- Basket-size distribution.
- Product co-occurrence.
- Support.
- Confidence.
- Lift.
- Product association analysis.

Key results:
- 3,346,083 baskets.
- Average basket size: 10.11 items.
- 4,945 unique product pairs.
- Product affinity analysis based on the top 100 products.

Documentation: [`BASKET_PRODUCT_AFFINITY_ANALYTICS.md`](docs/BASKET_PRODUCT_AFFINITY_ANALYTICS.md)

### 06. Time-Based Order Intelligence

**Objective:** Identify ordering patterns by day of week and hour of day.

Key capabilities:
- Weekly order distribution.
- Hourly purchasing activity.
- Day-hour analytical matrix.
- Peak ordering period identification.

Key results:
- 3,421,083 orders analyzed.
- 168 day-hour combinations.
- Monday at 10:00 is the highest-volume day-hour slot.

Documentation: [`TIME_BASED_ORDER_INTELLIGENCE.md`](docs/TIME_BASED_ORDER_INTELLIGENCE.md)

### 07. Customer Purchase Interval & Retention Intelligence

**Objective:** Analyze customer purchase cycles and historical ordering consistency.

Key capabilities:
- Average purchase intervals.
- Median purchase intervals.
- Purchase cycle segmentation.
- Interval consistency segmentation.
- Customer-level retention behavior analysis.

Key results:
- 206,209 customers analyzed.
- 3,008,665 recorded purchase intervals.
- Five purchase-cycle segments.
- Three interval-consistency segments.

Documentation: [`CUSTOMER_PURCHASE_INTERVAL_INTELLIGENCE.md`](docs/CUSTOMER_PURCHASE_INTERVAL_INTELLIGENCE.md)

### 08. Customer Department Affinity & Preference Intelligence

**Objective:** Identify customer-level department preferences and category purchasing behavior.

Key capabilities:
- Department purchase share.
- Customer-department purchase volume.
- Department reorder rates.
- Customer department preference ranking.
- Customer department diversity segmentation.
- Preference concentration analysis.

Key results:
- 2,232,789 customer-department records.
- 206,209 customers.
- 21 departments.
- Three analytical indexes.
- Six validation checks passed.

Performance benchmark:
- Department-volume top-10 query execution: 1.731 ms.

Documentation: [`CUSTOMER_DEPARTMENT_AFFINITY_ANALYTICS.md`](docs/CUSTOMER_DEPARTMENT_AFFINITY_ANALYTICS.md)

## Data Quality & Validation

Data integrity is a core component of this project.

Validation covers:

- Primary key integrity.
- Foreign key integrity.
- Orphan record detection.
- Source-to-warehouse reconciliation.
- Duplicate detection.
- Customer and order consistency.
- Aggregation reconciliation.
- Analytical percentage validation.
- Ranking integrity.

### Validation Results

| Validation Area | Result |
|---|---|
| Warehouse master audit | 9/9 PASS |
| Fact order validation | 5/5 PASS |
| Fact order-item validation | 6/6 PASS |
| Index validation | 3/3 PASS |
| Product performance validation | 4/4 PASS |
| Department performance validation | 5/5 PASS |
| Reorder behavior validation | 7/7 PASS |
| Customer behavior validation | 11/11 PASS |
| Basket and product affinity | 9/9 PASS |
| Basket-size validation | 9/9 PASS |
| Time intelligence validation | 9/9 PASS |
| Purchase interval validation | 10/10 PASS |
| Department affinity validation | 6/6 PASS |

## Performance Engineering

The project uses PostgreSQL indexing and execution-plan analysis to understand query performance.

Performance techniques include:

- B-tree indexing.
- Composite indexes.
- Unique indexes.
- Materialized view indexing.
- Query plan inspection.
- Buffer analysis.
- Table statistics updates.
- Dedicated temporary tablespace for heavy processing.

### Selected Benchmark Results

| Analytical Query | Observed Execution Time |
|---|---:|
| Customer lookup | 12.315 ms |
| Time lookup | 369.130 ms |
| Product bitmap index query | 54.125 ms |
| Customer behavior benchmark | 163.268 ms |
| Product affinity query | 5.272 ms |
| Basket distribution query | 778.233 ms |
| Department affinity top-10 query | 1.731 ms |

These are observed development-environment measurements, not guaranteed production SLAs.

Full benchmark documentation: [`WAREHOUSE_PERFORMANCE_BENCHMARK.md`](docs/WAREHOUSE_PERFORMANCE_BENCHMARK.md)

## Repository Structure

```text
SQL-instacart-enterprise-data-platform/
│
├── data/
│   └── raw/
│
├── docs/
│   ├── DATABASE_ARCHITECTURE.md
│   ├── WAREHOUSE_ARCHITECTURE.md
│   ├── WAREHOUSE_PERFORMANCE_BENCHMARK.md
│   ├── REORDER_BEHAVIOR_ANALYTICS.md
│   ├── CUSTOMER_BEHAVIOR_ANALYTICS.md
│   ├── BASKET_PRODUCT_AFFINITY_ANALYTICS.md
│   ├── TIME_BASED_ORDER_INTELLIGENCE.md
│   ├── CUSTOMER_PURCHASE_INTERVAL_INTELLIGENCE.md
│   └── CUSTOMER_DEPARTMENT_AFFINITY_ANALYTICS.md
│
├── sql/
│   ├── beginner/
│   ├── intermediate/
│   ├── advanced/
│   ├── professional/
│   │   └── 01_customer_department_affinity_staging.sql
│   └── analytics/
│       ├── 01_product_performance_view.sql
│       ├── 04_department_performance_view.sql
│       ├── 06_reorder_behavior_view.sql
│       ├── 09_customer_behavior_view.sql
│       ├── 12_basket_product_affinity.sql
│       ├── 16_day_hour_order_intelligence.sql
│       ├── 18_customer_purchase_interval_intelligence.sql
│       ├── 20_customer_department_affinity.sql
│       └── 21_validate_customer_department_affinity.sql
│
├── .gitignore
└── README.md
```

*The structure above highlights major project components rather than listing every SQL script.*

## Getting Started

### Prerequisites

- PostgreSQL 18.
- pgAdmin or `psql`.
- Git.
- Instacart dataset files.
- Sufficient local disk space for warehouse and staging operations.

### 1. Clone the Repository

```bash
git clone https://github.com/Rauof-Qadir/SQL-instacart-enterprise-data-platform.git

cd SQL-instacart-enterprise-data-platform
```

### 2. Create the Database

```sql
CREATE DATABASE instacart_intelligence;
```

Connect to the database:

```bash
psql -U postgres -d instacart_intelligence
```

### 3. Configure the Warehouse

Follow the database architecture and warehouse documentation for schema creation, data loading, staging, and production warehouse setup.

### 4. Execute Analytics Modules

Execute the SQL scripts in dependency order after the required warehouse tables have been populated.

For Module 8, the staging pipeline must be prepared before creating the final analytical materialized view:

```text
sql/professional/01_customer_department_affinity_staging.sql
sql/analytics/20_customer_department_affinity.sql
sql/analytics/21_validate_customer_department_affinity.sql
```

**Important:** The Module 8 staging script rebuilds large UNLOGGED staging tables and requires the `instacart_temp` tablespace. Configure the tablespace and PostgreSQL permissions before execution.

Other analytics modules also have their own dependencies and validation scripts.

## Business Value

The analytical platform provides a foundation for several business use cases:

| Business Area | Potential Application |
|---|---|
| Product Analytics | Product performance monitoring |
| Customer Analytics | Customer behavior segmentation |
| Recommendation Systems | Product affinity and category personalization |
| Basket Analytics | Cross-selling opportunities |
| Retention Analytics | Historical purchasing-cycle analysis |
| Marketing Analytics | Department-level customer targeting |
| Machine Learning | Behavioral feature engineering |

## Dataset Limitations

The original Instacart dataset has important analytical limitations:

- It does not provide actual transaction prices.
- It does not provide revenue or profit metrics.
- Its order timing information does not represent calendar transaction dates.
- Historical purchase behavior does not establish future purchase intent.
- Product associations are observational and do not establish causation.
- Customer segments are descriptive, not automatically predictive.

The project does not fabricate missing financial or calendar information.

## Future Enhancements

Potential future development directions:

- Advanced customer segmentation using clustering.
- Product recommendation models.
- Market basket recommendation services.
- Customer purchase propensity modeling.
- Feature engineering pipelines for machine learning.
- Automated materialized view refresh workflows.
- BI dashboard integration.
- Data pipeline orchestration.
- FastAPI-based analytical services.

## Skills Demonstrated

**Data Engineering**
- Relational data modeling.
- Dimensional warehouse design.
- Data staging and transformation.
- Data quality auditing.
- Warehouse reconciliation.

**SQL & Database Engineering**
- Advanced PostgreSQL.
- Multi-table joins.
- Aggregations and CTEs.
- Window functions.
- Materialized views.
- B-tree and composite indexes.
- Query execution-plan analysis.

**Analytics & Business Intelligence**
- Product and department analytics.
- Customer behavior analysis.
- Basket and affinity analysis.
- Purchase interval analysis.
- Customer preference intelligence.
- Business insight development.

**Software Engineering**
- Modular SQL organization.
- Reusable validation scripts.
- Version control.
- Technical documentation.
- Reproducible analytical workflows.

---

## Author

**Rauof Qadir**

Software Engineer | Data Science & Analytics Enthusiast

GitHub: [Rauof-Qadir](https://github.com/Rauof-Qadir)

Project Repository: [SQL Instacart Enterprise Data Platform](https://github.com/Rauof-Qadir/SQL-instacart-enterprise-data-platform)

---

<p align="center">

  **Built with PostgreSQL 18 and Advanced SQL**

  *Turning large-scale grocery transaction data into actionable business intelligence.*

</p>