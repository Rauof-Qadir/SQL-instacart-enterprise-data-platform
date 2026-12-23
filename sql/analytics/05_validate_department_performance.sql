
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- DEPARTMENT PERFORMANCE VALIDATION
-- ============================================================

WITH validation AS (

    SELECT
        'DEPARTMENT COUNT' AS check_name,
        (
            SELECT COUNT(*)
            FROM warehouse.v_department_performance
        )::BIGINT AS actual_value,
        (
            SELECT COUNT(DISTINCT department_name)
            FROM warehouse.dim_product
        )::BIGINT AS expected_value

    UNION ALL

    SELECT
        'PRODUCT COUNT RECONCILIATION',
        (
            SELECT SUM(total_products)
            FROM warehouse.v_department_performance
        ),
        (
            SELECT COUNT(DISTINCT dp.product_key)
            FROM warehouse.dim_product dp
            INNER JOIN warehouse.fact_order_item foi
                ON dp.product_key = foi.product_key
        )

    UNION ALL

    SELECT
        'UNIT RECONCILIATION',
        (
            SELECT SUM(total_units_purchased)
            FROM warehouse.v_department_performance
        ),
        (
            SELECT COUNT(*)
            FROM warehouse.fact_order_item
        )

    UNION ALL

    SELECT
        'REORDERED UNITS RECONCILIATION',
        (
            SELECT SUM(reordered_units)
            FROM warehouse.v_department_performance
        ),
        (
            SELECT COALESCE(SUM(reordered), 0)
            FROM warehouse.fact_order_item
        )

    UNION ALL

    SELECT
        'DUPLICATE DEPARTMENT CHECK',
        (
            SELECT COUNT(*) - COUNT(DISTINCT department_name)
            FROM warehouse.v_department_performance
        ),
        0::BIGINT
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
