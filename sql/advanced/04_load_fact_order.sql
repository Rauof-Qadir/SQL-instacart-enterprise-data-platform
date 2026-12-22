
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 41: LOAD ORDER FACT
-- Grain: One row per order
-- ============================================================

BEGIN;

INSERT INTO warehouse.fact_order (
    order_id,
    user_key,
    time_key,
    order_number,
    order_dow,
    days_since_prior_order,
    eval_set
)
SELECT
    o.order_id,
    u.user_key,
    t.time_key,
    o.order_number,
    o.order_dow,
    o.days_since_prior_order,
    o.eval_set
FROM staging.orders o
JOIN warehouse.dim_user u
    ON o.user_id = u.user_id
JOIN warehouse.dim_time t
    ON o.order_hour_of_day = t.hour_24;

COMMIT;
