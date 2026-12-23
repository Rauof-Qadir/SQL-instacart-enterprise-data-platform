
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- MATERIALIZED PRODUCT PERFORMANCE INTELLIGENCE
-- ============================================================

CREATE MATERIALIZED VIEW warehouse.mv_product_performance AS

SELECT
    dp.product_key,
    dp.product_id,
    dp.product_name,
    dp.aisle_name,
    dp.department_name,

    COUNT(*) AS total_units_purchased,

    COUNT(DISTINCT foi.order_id) AS total_orders,

    SUM(foi.reordered) AS reordered_units,

    ROUND(
        100.0 * SUM(foi.reordered)
        / NULLIF(COUNT(*), 0),
        2
    ) AS reorder_rate_pct,

    ROUND(
        AVG(foi.add_to_cart_order),
        2
    ) AS avg_cart_position,

    COUNT(*) FILTER (
        WHERE foi.source_partition = 'prior'
    ) AS prior_units,

    COUNT(*) FILTER (
        WHERE foi.source_partition = 'train'
    ) AS train_units

FROM warehouse.fact_order_item foi

INNER JOIN warehouse.dim_product dp
    ON foi.product_key = dp.product_key

GROUP BY
    dp.product_key,
    dp.product_id,
    dp.product_name,
    dp.aisle_name,
    dp.department_name;

-- Unique index for fast product-level lookups
CREATE UNIQUE INDEX idx_mv_product_performance_key
ON warehouse.mv_product_performance (product_key);
