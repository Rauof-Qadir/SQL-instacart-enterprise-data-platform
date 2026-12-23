
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- DEPARTMENT PERFORMANCE INTELLIGENCE
-- ============================================================

CREATE OR REPLACE VIEW warehouse.v_department_performance AS

SELECT
    department_name,

    COUNT(DISTINCT product_key) AS total_products,

    SUM(total_units_purchased) AS total_units_purchased,

    SUM(reordered_units) AS reordered_units,

    ROUND(
        100.0 * SUM(reordered_units)
        / NULLIF(SUM(total_units_purchased), 0),
        2
    ) AS reorder_rate_pct,

    ROUND(
        SUM(avg_cart_position * total_units_purchased)
        / NULLIF(SUM(total_units_purchased), 0),
        2
    ) AS weighted_avg_cart_position

FROM warehouse.mv_product_performance

GROUP BY department_name;
