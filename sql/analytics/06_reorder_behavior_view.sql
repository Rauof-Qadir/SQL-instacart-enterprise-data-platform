
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- REORDER BEHAVIOR INTELLIGENCE
-- ORDER-LEVEL AGGREGATION
-- ============================================================

CREATE OR REPLACE VIEW warehouse.v_reorder_behavior AS

WITH per_order_items AS (

    SELECT
        order_id,
        COUNT(*) AS total_items,
        SUM(reordered) AS reordered_items

    FROM warehouse.fact_order_item

    GROUP BY order_id
)

SELECT
    fo.order_number,
    fo.eval_set,

    COUNT(*) AS total_orders,

    SUM(poi.total_items) AS total_items_purchased,

    SUM(poi.reordered_items) AS reordered_items,

    SUM(poi.total_items - poi.reordered_items)
        AS first_time_items,

    ROUND(
        100.0 * SUM(poi.reordered_items)
        / NULLIF(SUM(poi.total_items), 0),
        2
    ) AS reorder_rate_pct,

    ROUND(
        SUM(poi.total_items)::NUMERIC
        / NULLIF(COUNT(*), 0),
        2
    ) AS avg_items_per_order,

    ROUND(
        AVG(fo.days_since_prior_order),
        2
    ) AS avg_days_since_prior_order

FROM per_order_items poi

INNER JOIN warehouse.fact_order fo
    ON poi.order_id = fo.order_id

GROUP BY
    fo.order_number,
    fo.eval_set;
