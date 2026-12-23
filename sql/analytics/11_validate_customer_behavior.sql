
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- CUSTOMER BEHAVIOR INTELLIGENCE
-- MATERIALIZED VIEW VALIDATION
-- ============================================================

WITH
dimension_stats AS (
    SELECT COUNT(*) AS total_users
    FROM warehouse.dim_user
),

fact_stats AS (
    SELECT
        COUNT(*) FILTER (WHERE eval_set = 'prior') AS prior_orders,
        COUNT(*) FILTER (WHERE eval_set = 'train') AS train_orders,
        COUNT(*) FILTER (WHERE eval_set = 'test') AS test_orders
    FROM warehouse.fact_order
),

customer_stats AS (
    SELECT
        COUNT(*) AS total_customers,
        COUNT(DISTINCT user_key) AS unique_customers,

        SUM(prior_orders) AS prior_orders,
        SUM(train_orders) AS train_orders,
        SUM(test_orders) AS test_orders,

        COUNT(*) FILTER (
            WHERE customer_segment = 'Unclassified'
               OR customer_segment IS NULL
        ) AS unclassified_customers,

        COUNT(DISTINCT customer_segment) AS segment_count,

        COUNT(*) FILTER (
            WHERE avg_days_between_prior_orders IS NULL
               OR avg_days_between_prior_orders < 0
        ) AS invalid_avg_gaps,

        COUNT(*) FILTER (
            WHERE active_ordering_days NOT BETWEEN 1 AND 7
               OR active_ordering_days IS NULL
        ) AS invalid_active_days,

        COUNT(*) FILTER (
            WHERE
                (prior_orders BETWEEN 3 AND 5
                    AND customer_segment <> 'Low Frequency')
                OR
                (prior_orders BETWEEN 6 AND 19
                    AND customer_segment <> 'Regular')
                OR
                (prior_orders BETWEEN 20 AND 36
                    AND customer_segment <> 'Loyal')
                OR
                (prior_orders >= 37
                    AND customer_segment <> 'Power Customers')
        ) AS segmentation_errors

    FROM warehouse.mv_customer_behavior
),

duplicate_stats AS (
    SELECT COUNT(*) AS duplicate_keys
    FROM (
        SELECT user_key
        FROM warehouse.mv_customer_behavior
        GROUP BY user_key
        HAVING COUNT(*) > 1
    ) duplicates
)

SELECT
    check_name,
    actual_value,
    expected_value,
    CASE
        WHEN actual_value = expected_value THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM (

    SELECT
        'CUSTOMER_ROW_COUNT' AS check_name,
        c.total_customers::BIGINT AS actual_value,
        d.total_users::BIGINT AS expected_value
    FROM customer_stats c
    CROSS JOIN dimension_stats d

    UNION ALL

    SELECT
        'UNIQUE_CUSTOMER_KEYS',
        c.unique_customers::BIGINT,
        c.total_customers::BIGINT
    FROM customer_stats c

    UNION ALL

    SELECT
        'DUPLICATE_CUSTOMER_KEYS',
        duplicate_keys::BIGINT,
        0::BIGINT
    FROM duplicate_stats

    UNION ALL

    SELECT
        'PRIOR_ORDER_RECONCILIATION',
        c.prior_orders::BIGINT,
        f.prior_orders::BIGINT
    FROM customer_stats c
    CROSS JOIN fact_stats f

    UNION ALL

    SELECT
        'TRAIN_ORDER_RECONCILIATION',
        c.train_orders::BIGINT,
        f.train_orders::BIGINT
    FROM customer_stats c
    CROSS JOIN fact_stats f

    UNION ALL

    SELECT
        'TEST_ORDER_RECONCILIATION',
        c.test_orders::BIGINT,
        f.test_orders::BIGINT
    FROM customer_stats c
    CROSS JOIN fact_stats f

    UNION ALL

    SELECT
        'UNCLASSIFIED_CUSTOMERS',
        unclassified_customers::BIGINT,
        0::BIGINT
    FROM customer_stats

    UNION ALL

    SELECT
        'CUSTOMER_SEGMENT_COUNT',
        segment_count::BIGINT,
        4::BIGINT
    FROM customer_stats

    UNION ALL

    SELECT
        'INVALID_AVERAGE_ORDER_GAPS',
        invalid_avg_gaps::BIGINT,
        0::BIGINT
    FROM customer_stats

    UNION ALL

    SELECT
        'INVALID_ACTIVE_ORDERING_DAYS',
        invalid_active_days::BIGINT,
        0::BIGINT
    FROM customer_stats

    UNION ALL

    SELECT
        'SEGMENTATION_RULE_ERRORS',
        segmentation_errors::BIGINT,
        0::BIGINT
    FROM customer_stats

) validation_results
ORDER BY check_name;
