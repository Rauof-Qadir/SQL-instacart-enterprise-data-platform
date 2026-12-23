SET temp_tablespaces = 'instacart_temp';
SET work_mem = '16MB';
SET max_parallel_workers_per_gather = 2;

DROP MATERIALIZED VIEW IF EXISTS warehouse.mv_customer_department_affinity;

CREATE MATERIALIZED VIEW warehouse.mv_customer_department_affinity
TABLESPACE instacart_temp
AS
WITH department_lookup AS (
    SELECT
        department_id,
        MIN(department_name) AS department_name
    FROM warehouse.dim_product
    GROUP BY department_id
),
customer_department_metrics AS (
    SELECT
        m.user_key,
        m.department_id,
        d.department_name,
        m.total_items_purchased,
        m.distinct_products_purchased,
        m.department_orders,
        m.reordered_items,
        m.first_time_items,
        SUM(m.total_items_purchased) OVER (
            PARTITION BY m.user_key
        ) AS customer_total_items,
        COUNT(*) OVER (
            PARTITION BY m.user_key
        ) AS customer_department_count,
        ROW_NUMBER() OVER (
            PARTITION BY m.user_key
            ORDER BY m.total_items_purchased DESC, m.department_id
        ) AS department_preference_rank
    FROM warehouse.stg_customer_department_metrics m
    INNER JOIN department_lookup d
        ON m.department_id = d.department_id
)
SELECT
    user_key,
    department_id,
    department_name,
    total_items_purchased,
    distinct_products_purchased,
    department_orders,
    reordered_items,
    first_time_items,
    customer_total_items,
    customer_department_count,
    department_preference_rank,
    ROUND(
        100.0 * total_items_purchased /
        NULLIF(customer_total_items, 0),
        2
    ) AS department_purchase_share_pct,
    ROUND(
        100.0 * reordered_items /
        NULLIF(total_items_purchased, 0),
        2
    ) AS reorder_rate_pct
FROM customer_department_metrics;

CREATE UNIQUE INDEX idx_customer_department_affinity_user_department
    ON warehouse.mv_customer_department_affinity (user_key, department_id);

CREATE INDEX idx_customer_department_affinity_preference
    ON warehouse.mv_customer_department_affinity
    (user_key, department_preference_rank);

CREATE INDEX idx_customer_department_affinity_department_volume
    ON warehouse.mv_customer_department_affinity
    (department_id, total_items_purchased DESC);

ANALYZE warehouse.mv_customer_department_affinity;
