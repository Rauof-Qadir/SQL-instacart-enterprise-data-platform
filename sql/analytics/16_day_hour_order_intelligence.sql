-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- DAY × HOUR ORDER INTELLIGENCE
-- ============================================================

CREATE MATERIALIZED VIEW warehouse.mv_day_hour_order_intelligence AS

WITH day_dimension AS (
    SELECT
        day_number,
        CASE day_number
            WHEN 0 THEN 'Sunday'
            WHEN 1 THEN 'Monday'
            WHEN 2 THEN 'Tuesday'
            WHEN 3 THEN 'Wednesday'
            WHEN 4 THEN 'Thursday'
            WHEN 5 THEN 'Friday'
            WHEN 6 THEN 'Saturday'
        END AS day_name
    FROM generate_series(0, 6) AS day_number
),

hour_dimension AS (
    SELECT
        time_key,
        hour_24,
        hour_label,
        time_period
    FROM warehouse.dim_time
),

order_distribution AS (
    SELECT
        fo.order_dow,
        fo.time_key,
        COUNT(*) AS total_orders
    FROM warehouse.fact_order fo
    GROUP BY
        fo.order_dow,
        fo.time_key
),

total_orders AS (
    SELECT COUNT(*) AS all_orders
    FROM warehouse.fact_order
)

SELECT
    dd.day_number AS order_dow,
    dd.day_name,
    hd.time_key,
    hd.hour_24,
    hd.hour_label,
    hd.time_period,

    COALESCE(od.total_orders, 0) AS total_orders,

    ROUND(
        100.0 * COALESCE(od.total_orders, 0)
        / NULLIF(t.all_orders, 0),
        4
    ) AS order_percentage,

    ROUND(
        100.0 * COALESCE(od.total_orders, 0)
        / NULLIF(
            SUM(COALESCE(od.total_orders, 0))
            OVER (PARTITION BY dd.day_number),
            0
        ),
        2
    ) AS percentage_within_day

FROM day_dimension dd
CROSS JOIN hour_dimension hd

LEFT JOIN order_distribution od
    ON dd.day_number = od.order_dow
   AND hd.time_key = od.time_key

CROSS JOIN total_orders t;

-- Unique key for every day-hour combination
CREATE UNIQUE INDEX idx_mv_day_hour_order_key
ON warehouse.mv_day_hour_order_intelligence
(order_dow, time_key);

-- Index for day-based analysis
CREATE INDEX idx_mv_day_hour_day
ON warehouse.mv_day_hour_order_intelligence
(order_dow);

-- Index for hourly ranking
CREATE INDEX idx_mv_day_hour_orders
ON warehouse.mv_day_hour_order_intelligence
(total_orders DESC);