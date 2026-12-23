
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- PRODUCT PERFORMANCE MATERIALIZED VIEW VALIDATION
-- ============================================================

WITH validation AS (

    SELECT
        'PRODUCT COVERAGE' AS check_name,
        COUNT(*)::BIGINT AS actual_value,
        (
            SELECT COUNT(DISTINCT product_key)
            FROM warehouse.fact_order_item
        )::BIGINT AS expected_value
    FROM warehouse.mv_product_performance

    UNION ALL

    SELECT
        'DUPLICATE PRODUCT KEYS',
        COUNT(*) - COUNT(DISTINCT product_key),
        0::BIGINT
    FROM warehouse.mv_product_performance

    UNION ALL

    SELECT
        'UNIT RECONCILIATION',
        (
            SELECT COALESCE(SUM(total_units_purchased), 0)
            FROM warehouse.mv_product_performance
        ),
        (
            SELECT COUNT(*)
            FROM warehouse.fact_order_item
        )

    UNION ALL

    SELECT
        'PRODUCT COVERAGE RECONCILIATION',
        (
            SELECT COUNT(*)
            FROM warehouse.dim_product
        ) - (
            SELECT COUNT(*)
            FROM warehouse.mv_product_performance
        ),
        (
            SELECT COUNT(*)
            FROM warehouse.dim_product dp
            LEFT JOIN warehouse.mv_product_performance mv
                ON dp.product_key = mv.product_key
            WHERE mv.product_key IS NULL
        )
)

SELECT
    check_name,
    actual_value,
    expected_value,
    CASE
        WHEN actual_value = expected_value THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM validation
ORDER BY check_name;
