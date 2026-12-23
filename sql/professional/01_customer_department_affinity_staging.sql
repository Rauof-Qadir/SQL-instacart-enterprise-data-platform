
-- ============================================================
-- PROJECT: Instacart Enterprise Data Platform
-- MODULE: Customer Department Affinity & Preference Intelligence
-- SCRIPT: Customer Department Affinity Staging Pipeline
-- DATABASE: PostgreSQL 18
--
-- PURPOSE:
--   1. Extract historical customer purchase-item records.
--   2. Enrich purchases with customer and department information.
--   3. Aggregate customer-department purchasing metrics.
--   4. Prepare staging tables for the final materialized view.
--
-- WARNING:
--   This script rebuilds both UNLOGGED staging tables.
--   It can require substantial processing time and disk space.
--   Execute only when a full staging rebuild is intended.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Session Configuration
-- ------------------------------------------------------------

SET temp_tablespaces = 'instacart_temp';
SET work_mem = '16MB';
SET max_parallel_workers_per_gather = 2;

-- ------------------------------------------------------------
-- 2. Remove Existing Staging Tables
-- ------------------------------------------------------------

DROP TABLE IF EXISTS
    warehouse.stg_customer_department_metrics;

DROP TABLE IF EXISTS
    warehouse.stg_customer_department_affinity;

-- ------------------------------------------------------------
-- 3. Build Purchase-Level Customer Department Staging
-- ------------------------------------------------------------

CREATE UNLOGGED TABLE
    warehouse.stg_customer_department_affinity
TABLESPACE instacart_temp
AS
SELECT
    fo.user_key,
    foi.order_id,
    foi.product_key,
    dp.department_id,
    foi.reordered
FROM warehouse.fact_order_item foi
INNER JOIN warehouse.fact_order fo
    ON foi.order_id = fo.order_id
INNER JOIN warehouse.dim_product dp
    ON foi.product_key = dp.product_key
WHERE
    foi.source_partition = 'prior'
    AND fo.eval_set = 'prior';

-- ------------------------------------------------------------
-- 4. Build Customer Department Aggregation
-- ------------------------------------------------------------

CREATE UNLOGGED TABLE
    warehouse.stg_customer_department_metrics
TABLESPACE instacart_temp
AS
SELECT
    user_key,
    department_id,

    COUNT(*) AS total_items_purchased,

    COUNT(DISTINCT product_key)
        AS distinct_products_purchased,

    COUNT(DISTINCT order_id)
        AS department_orders,

    SUM(reordered::numeric)
        AS reordered_items,

    COUNT(*) FILTER (
        WHERE reordered = 0
    ) AS first_time_items

FROM warehouse.stg_customer_department_affinity

GROUP BY
    user_key,
    department_id;

-- ------------------------------------------------------------
-- 5. Update Table Statistics
-- ------------------------------------------------------------

ANALYZE warehouse.stg_customer_department_affinity;

ANALYZE warehouse.stg_customer_department_metrics;

-- ------------------------------------------------------------
-- 6. Pipeline Reconciliation
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS staging_purchase_records,
    COUNT(*) FILTER (
        WHERE reordered = 1
    ) AS reordered_items,
    COUNT(*) FILTER (
        WHERE reordered = 0
    ) AS first_time_items
FROM warehouse.stg_customer_department_affinity;

SELECT
    COUNT(*) AS customer_department_records,
    COUNT(DISTINCT user_key) AS unique_customers,
    COUNT(DISTINCT department_id) AS departments,
    SUM(total_items_purchased) AS aggregated_items,
    SUM(reordered_items) AS reordered_items,
    SUM(first_time_items) AS first_time_items
FROM warehouse.stg_customer_department_metrics;

-- ============================================================
-- END OF CUSTOMER DEPARTMENT AFFINITY STAGING PIPELINE
-- ============================================================
