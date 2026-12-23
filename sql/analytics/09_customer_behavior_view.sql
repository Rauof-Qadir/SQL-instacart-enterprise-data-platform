
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- CUSTOMER BEHAVIOR INTELLIGENCE
-- CUSTOMER-LEVEL ANALYTICAL VIEW
-- ============================================================

CREATE OR REPLACE VIEW warehouse.v_customer_behavior AS

WITH customer_metrics AS (

    SELECT
        user_key,

        -- Historical purchase behavior
        COUNT(*) FILTER (
            WHERE eval_set = 'prior'
        ) AS prior_orders,

        -- Evaluation-set order counts
        COUNT(*) FILTER (
            WHERE eval_set = 'train'
        ) AS train_orders,

        COUNT(*) FILTER (
            WHERE eval_set = 'test'
        ) AS test_orders,

        -- Historical order sequence
        MIN(order_number) FILTER (
            WHERE eval_set = 'prior'
        ) AS first_prior_order_number,

        MAX(order_number) FILTER (
            WHERE eval_set = 'prior'
        ) AS last_prior_order_number,

        -- Average gap between historical orders
        ROUND(
            AVG(days_since_prior_order)
                FILTER (WHERE eval_set = 'prior'),
            2
        ) AS avg_days_between_prior_orders,

        -- Ordering weekday diversity
        COUNT(DISTINCT order_dow) FILTER (
            WHERE eval_set = 'prior'
        ) AS active_ordering_days

    FROM warehouse.fact_order

    GROUP BY user_key
)

SELECT
    user_key,

    prior_orders,
    train_orders,
    test_orders,

    first_prior_order_number,
    last_prior_order_number,

    avg_days_between_prior_orders,
    active_ordering_days,

    -- Frequency-based customer segmentation
    CASE
        WHEN prior_orders BETWEEN 3 AND 5
            THEN 'Low Frequency'

        WHEN prior_orders BETWEEN 6 AND 19
            THEN 'Regular'

        WHEN prior_orders BETWEEN 20 AND 36
            THEN 'Loyal'

        WHEN prior_orders >= 37
            THEN 'Power Customers'

        ELSE 'Unclassified'
    END AS customer_segment

FROM customer_metrics;
