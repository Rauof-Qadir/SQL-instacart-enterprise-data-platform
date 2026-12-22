# 🏗️ Instacart Database Architecture

\<p align="center">
&#x20; \<strong>Enterprise Grocery Intelligence & Data Platform\</strong>
\</p>

\<p align="center">
&#x20; \<img src="[https://img.shields.io/badge/Architecture-Relational%20Database-2563EB?style=for-the-badge](https://img.shields.io/badge/Architecture-Relational%20Database-2563EB?style=for-the-badge)" />
&#x20; \<img src="[https://img.shields.io/badge/Data%20Model-ER%20Design-7C3AED?style=for-the-badge](https://img.shields.io/badge/Data%20Model-ER%20Design-7C3AED?style=for-the-badge)" />
&#x20; \<img src="[https://img.shields.io/badge/Records-37.29M-059669?style=for-the-badge](https://img.shields.io/badge/Records-37.29M-059669?style=for-the-badge)" />
&#x20; \<img src="[https://img.shields.io/badge/Data%20Quality-PASS-16A34A?style=for-the-badge](https://img.shields.io/badge/Data%20Quality-PASS-16A34A?style=for-the-badge)" />
\</p>

\<p align="center">
&#x20; \<em>Database structure, entity relationships, integrity constraints, and data architecture documentation.\</em>
\</p>

---

## 📌 1. Architecture Overview

The database architecture is designed to organize large-scale grocery transaction data into logically connected relational entities.

The model separates customer orders, purchased products, product classifications, and supporting reference data to enable reliable analytics and downstream machine learning workflows.

### Architecture Highlights

| Component                 | Description               |
| ------------------------- | ------------------------- |
| Data Model                | Relational database model |
| Source Entities           | 6 CSV datasets            |
| Total Source Records      | 37,290,032                |
| Primary Keys              | 4 validated               |
| Foreign Key Relationships | 6 validated               |
| Business Rules            | 15 validated              |
| Composite Key Validation  | 33.82M rows               |
| Duplicate Composite Keys  | 0                         |

---

## 🧩 2. Entity Relationship Diagram (ERD)

The following diagram illustrates the logical relationships between the source entities.

```mermaid
erDiagram

    AISLES ||--o{ PRODUCTS : classifies
    DEPARTMENTS ||--o{ PRODUCTS : organizes

    PRODUCTS ||--o{ ORDER_PRODUCTS_PRIOR : purchased_as
    PRODUCTS ||--o{ ORDER_PRODUCTS_TRAIN : purchased_as

    ORDERS ||--o{ ORDER_PRODUCTS_PRIOR : contains
    ORDERS ||--o{ ORDER_PRODUCTS_TRAIN : contains

    AISLES {
        int aisle_id PK
        string aisle
    }

    DEPARTMENTS {
        int department_id PK
        string department
    }

    PRODUCTS {
        int product_id PK
        string product_name
        int aisle_id FK
        int department_id FK
    }

    ORDERS {
        int order_id PK
        int user_id
        string eval_set
        int order_number
        int order_dow
        int order_hour_of_day
        float days_since_prior_order
    }

    ORDER_PRODUCTS_PRIOR {
        int order_id PK,FK
        int product_id PK,FK
        int add_to_cart_order
        int reordered
    }

    ORDER_PRODUCTS_TRAIN {
        int order_id PK,FK
        int product_id PK,FK
        int add_to_cart_order
        int reordered
    }
```

> **Note:** The diagram represents the logical source-data model. The `user_id` field is present in `orders.csv`, but a separate customer entity is not included in the six supplied datasets.

---

## 🗂️ 3. Entity & Table Definitions

### 3.1 Reference Entities

| Table         | Primary Key     | Description                                          |
| ------------- | --------------- | ---------------------------------------------------- |
| `aisles`      | `aisle_id`      | Grocery aisle classification                         |
| `departments` | `department_id` | High-level grocery department classification         |
| `products`    | `product_id`    | Product catalog with aisle and department references |

### 3.2 Transaction Entities

| Table                   | Primary Key             | Description                                     |
| ----------------------- | ----------------------- | ----------------------------------------------- |
| `orders`                | `order_id`              | Customer order history and temporal information |
| `order_products__prior` | `order_id + product_id` | Historical order-product associations           |
| `order_products__train` | `order_id + product_id` | Training order-product associations             |

---

## 🔑 4. Primary Key Design

Primary keys uniquely identify records within their respective entities.

| Entity      | Primary Key     | Validation Result |
| ----------- | --------------- | ----------------- |
| Aisles      | `aisle_id`      | ✅ PASS            |
| Departments | `department_id` | ✅ PASS            |
| Products    | `product_id`    | ✅ PASS            |
| Orders      | `order_id`      | ✅ PASS            |

### Composite Primary Keys

The order-product tables use a composite key:

```sql
PRIMARY KEY (order_id, product_id)
```

This combination uniquely identifies each product within an order.

Both prior and train datasets were validated for composite-key uniqueness.

---

## 🔗 5. Foreign Key Relationships

| Child Entity         | Foreign Key     | Parent Entity | Referenced Key  |
| -------------------- | --------------- | ------------- | --------------- |
| Products             | `aisle_id`      | Aisles        | `aisle_id`      |
| Products             | `department_id` | Departments   | `department_id` |
| Order Products Prior | `order_id`      | Orders        | `order_id`      |
| Order Products Prior | `product_id`    | Products      | `product_id`    |
| Order Products Train | `order_id`      | Orders        | `order_id`      |
| Order Products Train | `product_id`    | Products      | `product_id`    |

### Referential Integrity

All six foreign-key relationships were validated against their parent datasets.

**Result: 0 orphan records across all validated relationships.**

---

## 📊 6. Dataset Distribution

| Dataset                     |        Records | Columns |
| --------------------------- | -------------: | ------: |
| `aisles.csv`                |            134 |       2 |
| `departments.csv`           |             21 |       2 |
| `orders.csv`                |      3,421,083 |       7 |
| `order_products__prior.csv` |     32,434,489 |       4 |
| `order_products__train.csv` |      1,384,617 |       4 |
| `products.csv`              |         49,688 |       4 |
| **Total**                   | **37,290,032** |       — |

\<details>
\<summary>\<strong>Dataset storage footprint\</strong>\</summary>

| Dataset                   | Approximate Size |
| ------------------------- | ---------------: |
| aisles.csv                |          0.00 MB |
| departments.csv           |          0.00 MB |
| orders.csv                |        103.92 MB |
| order_products__prior.csv |        550.80 MB |
| order_products__train.csv |         23.54 MB |
| products.csv              |          2.07 MB |

\</details>

---

## 🛡️ 7. Data Integrity & Validation

The database architecture was supported by dedicated Python validation scripts and machine-readable audit reports.

### Validation Scorecard

| Validation Category      |          Checks | Result         |
| ------------------------ | --------------: | -------------- |
| Primary & Foreign Keys   |              10 | ✅ 10/10 PASS   |
| Business Rules           |              15 | ✅ 15/15 PASS   |
| Composite Key Uniqueness | 33,819,106 rows | ✅ 0 duplicates |
| Dataset Profiling        |         6 files | ✅ Complete     |
| Missing Value Analysis   |         6 files | ✅ Complete     |

### Business Rules Enforced

- `order_id` and `user_id` must be positive integers.
- `order_number` must be positive.
- `order_dow` must be between 0 and 6.
- `order_hour_of_day` must be between 0 and 23.
- `eval_set` must belong to `prior`, `train`, or `test`.
- `days_since_prior_order` may be NULL or between 0 and 30.
- `reordered` must contain binary values (`0` or `1`).
- `add_to_cart_order` must be positive.

### Missing Value Handling

The `days_since_prior_order` column contains 206,209 missing values.

These missing values are preserved because they represent orders without an available previous-order interval, rather than automatically treating them as zero.

---

## 🔄 8. Logical Data Flow

```mermaid
flowchart TD
    A["Raw CSV Datasets"] --> B["Dataset Profiling"]
    B --> C["Data Quality Validation"]
    C --> D["Primary & Foreign Key Audit"]
    D --> E["Business Rule Validation"]
    E --> F["Composite Key Validation"]
    F --> G["Master Data Quality Report"]
    G --> H["Database Architecture"]
    H --> I["Downstream Analytics & ML"]
```

This workflow establishes a validated foundation before downstream analytical and machine learning development.

---

## ⚙️ 9. Database Design Decisions

| Design Decision              | Rationale                                                                  |
| ---------------------------- | -------------------------------------------------------------------------- |
| Separate reference entities  | Avoids repeating aisle and department descriptions in every product record |
| Dedicated orders entity      | Keeps order-level attributes separate from purchased products              |
| Composite order-product key  | Identifies each product within an order                                    |
| Preserve NULL intervals      | Retains the semantic meaning of missing previous-order history             |
| Validate foreign keys        | Prevents invalid relationships between source entities                     |
| Streaming validation         | Supports large CSV files without loading all records into memory           |
| SQLite-based duplicate audit | Enables disk-backed composite-key validation                               |

---

## 📁 10. Validation Artifacts

The following machine-readable reports provide evidence for the documented architecture and integrity checks.

| Artifact                          | Purpose                                        |
| --------------------------------- | ---------------------------------------------- |
| `dataset_profile.json`            | Dataset structure, sizes, and column profiling |
| `key_validation_report.json`      | Primary and foreign key audit                  |
| `business_rules_report.json`      | Business rule validation results               |
| `composite_key_report.json`       | Composite-key uniqueness results               |
| `data_quality_master_report.json` | Consolidated quality assessment                |

---

## 🎯 11. Architecture Outcome

The logical relational model provides a structured foundation for:

- Grocery transaction analytics.
- Customer purchasing behavior analysis.
- Product affinity and reorder analysis.
- Market basket analysis.
- Customer segmentation.
- Recommendation system development.
- Machine learning feature engineering.

\<p align="center">   \<strong>Built with a focus on data integrity, scalable validation, and analytical readiness.\</strong> \</p>

\<p align="center">   \<sub>Instacart Enterprise Grocery Intelligence & Data Platform | Database Architecture Documentation\</sub> \</p>
