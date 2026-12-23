
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- BASKET & PRODUCT AFFINITY ANALYTICS
-- BASKET SIZE INTELLIGENCE
-- ============================================================

CREATE MATERIALIZED VIEW warehouse.mv_basket_size AS

SELECT
    order_id,

    COUNT(*) AS basket_size,

    SUM(reordered) AS reordered_items,

    COUNT(*) - SUM(reordered) AS first_time_items,

    ROUND(
        100.0 * SUM(reordered)
        / NULLIF(COUNT(*), 0),
        2
    ) AS basket_reorder_rate_pct

FROM warehouse.fact_order_item

GROUP BY order_id;


-- Unique order-level lookup
CREATE UNIQUE INDEX idx_mv_basket_size_order_id
ON warehouse.mv_basket_size (order_id);


-- Basket size filtering
CREATE INDEX idx_mv_basket_size_size
ON warehouse.mv_basket_size (basket_size);
