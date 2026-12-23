-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- CUSTOMER PURCHASE INTERVAL INTELLIGENCE
-- ============================================================

DROP MATERIALIZED VIEW IF EXISTS
warehouse.mv_customer_purchase_interval CASCADE;

CREATE MATERIALIZED VIEW warehouse.mv_customer_purchase_interval AS

WITH interval_metrics AS (

    SELECT
        fo.user_key,

        COUNT(*) AS prior_orders,

        COUNT(fo.days_since_prior_order)
            AS recorded_intervals,

        ROUND(
            AVG(fo.days_since_prior_order),
            2
        ) AS avg_purchase_interval_days,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY fo.days_since_prior_order
            ) AS median_purchase_interval_days,

        MIN(fo.days_since_prior_order)
            AS min_purchase_interval_days,

        MAX(fo.days_since_prior_order)
            AS max_purchase_interval_days,

        ROUND(
            STDDEV_POP(fo.days_since_prior_order),
            2
        ) AS interval_stddev_days

    FROM warehouse.fact_order fo

    WHERE fo.eval_set = 'prior'

    GROUP BY fo.user_key
),

customer_profile AS (

    SELECT
        *,

        CASE
            WHEN avg_purchase_interval_days = 0
                THEN 'Same Day'

            WHEN avg_purchase_interval_days <= 7
                THEN 'Very Frequent'

            WHEN avg_purchase_interval_days <= 14
                THEN 'Frequent'

            WHEN avg_purchase_interval_days <= 21
                THEN 'Moderate'

            ELSE 'Infrequent'
        END AS purchase_cycle_segment,

        CASE
            WHEN interval_stddev_days IS NULL
                THEN 'Insufficient Interval Data'

            WHEN interval_stddev_days <= 3
                THEN 'Highly Consistent'

            WHEN interval_stddev_days <= 7
                THEN 'Moderately Consistent'

            ELSE 'Variable'
        END AS interval_consistency_segment

    FROM interval_metrics
)

SELECT
    user_key,
    prior_orders,
    recorded_intervals,

    avg_purchase_interval_days,

    ROUND(
        median_purchase_interval_days::numeric,
        2
    ) AS median_purchase_interval_days,

    min_purchase_interval_days,
    max_purchase_interval_days,
    interval_stddev_days,

    purchase_cycle_segment,
    interval_consistency_segment

FROM customer_profile;

-- ============================================================
-- INDEXES
-- ============================================================

CREATE UNIQUE INDEX idx_mv_customer_purchase_interval_user
ON warehouse.mv_customer_purchase_interval(user_key);

CREATE INDEX idx_mv_customer_purchase_interval_cycle
ON warehouse.mv_customer_purchase_interval(purchase_cycle_segment);

CREATE INDEX idx_mv_customer_purchase_interval_consistency
ON warehouse.mv_customer_purchase_interval(interval_consistency_segment);

CREATE INDEX idx_mv_customer_purchase_interval_avg
ON warehouse.mv_customer_purchase_interval(avg_purchase_interval_days);

CREATE INDEX idx_mv_customer_purchase_interval_segment_avg
ON warehouse.mv_customer_purchase_interval(
    purchase_cycle_segment,
    avg_purchase_interval_days DESC
);