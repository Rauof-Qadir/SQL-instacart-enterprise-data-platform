
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- CUSTOMER PURCHASE INTERVAL VALIDATION
-- ============================================================

-- 1. CUSTOMER ROW COUNT
SELECT
    '01_CUSTOMER_ROW_COUNT' AS validation,
    COUNT(*) AS actual_value,
    206209 AS expected_value,
    CASE WHEN COUNT(*) = 206209
         THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_customer_purchase_interval;

-- 2. UNIQUE CUSTOMER KEYS
SELECT
    '02_DUPLICATE_CUSTOMER_KEYS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0
         THEN 'PASS' ELSE 'FAIL' END AS status
FROM (
    SELECT user_key
    FROM warehouse.mv_customer_purchase_interval
    GROUP BY user_key
    HAVING COUNT(*) > 1
) duplicates;

-- 3. NULL CUSTOMER KEYS
SELECT
    '03_NULL_CUSTOMER_KEYS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0
         THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_customer_purchase_interval
WHERE user_key IS NULL;

-- 4. PRIOR ORDER RECONCILIATION
SELECT
    '04_PRIOR_ORDER_RECONCILIATION' AS validation,
    SUM(prior_orders) AS actual_value,
    (SELECT COUNT(*)
     FROM warehouse.fact_order
     WHERE eval_set = 'prior') AS expected_value,
    CASE
        WHEN SUM(prior_orders) = (
            SELECT COUNT(*)
            FROM warehouse.fact_order
            WHERE eval_set = 'prior'
        )
        THEN 'PASS' ELSE 'FAIL'
    END AS status
FROM warehouse.mv_customer_purchase_interval;

-- 5. RECORDED INTERVAL RECONCILIATION
SELECT
    '05_RECORDED_INTERVAL_RECONCILIATION' AS validation,
    SUM(recorded_intervals) AS actual_value,
    (SELECT COUNT(days_since_prior_order)
     FROM warehouse.fact_order
     WHERE eval_set = 'prior') AS expected_value,
    CASE
        WHEN SUM(recorded_intervals) = (
            SELECT COUNT(days_since_prior_order)
            FROM warehouse.fact_order
            WHERE eval_set = 'prior'
        )
        THEN 'PASS' ELSE 'FAIL'
    END AS status
FROM warehouse.mv_customer_purchase_interval;

-- 6. NULL INTERVAL METRICS
SELECT
    '06_NULL_INTERVAL_METRICS' AS validation,
    COUNT(*) FILTER (
        WHERE avg_purchase_interval_days IS NULL
           OR median_purchase_interval_days IS NULL
           OR interval_stddev_days IS NULL
    ) AS actual_value,
    0 AS expected_value,
    CASE
        WHEN COUNT(*) FILTER (
            WHERE avg_purchase_interval_days IS NULL
               OR median_purchase_interval_days IS NULL
               OR interval_stddev_days IS NULL
        ) = 0
        THEN 'PASS' ELSE 'FAIL'
    END AS status
FROM warehouse.mv_customer_purchase_interval;

-- 7. INVALID INTERVAL RANGES
SELECT
    '07_INVALID_INTERVAL_RANGES' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0
         THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_customer_purchase_interval
WHERE avg_purchase_interval_days < 0
   OR avg_purchase_interval_days > 30
   OR median_purchase_interval_days < 0
   OR median_purchase_interval_days > 30
   OR min_purchase_interval_days < 0
   OR max_purchase_interval_days > 30
   OR min_purchase_interval_days > max_purchase_interval_days
   OR interval_stddev_days < 0;

-- 8. PURCHASE CYCLE SEGMENT VALIDATION
SELECT
    '08_INVALID_PURCHASE_CYCLE_SEGMENTS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0
         THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_customer_purchase_interval
WHERE purchase_cycle_segment NOT IN (
    'Same Day',
    'Very Frequent',
    'Frequent',
    'Moderate',
    'Infrequent'
)
OR purchase_cycle_segment IS NULL;

-- 9. INTERVAL CONSISTENCY SEGMENT VALIDATION
SELECT
    '09_INVALID_CONSISTENCY_SEGMENTS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0
         THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_customer_purchase_interval
WHERE interval_consistency_segment NOT IN (
    'Highly Consistent',
    'Moderately Consistent',
    'Variable',
    'Insufficient Interval Data'
)
OR interval_consistency_segment IS NULL;

-- 10. EXISTING CUSTOMER MODEL RECONCILIATION
SELECT
    '10_EXISTING_MODEL_RECONCILIATION' AS validation,
    COUNT(*) FILTER (
        WHERE n.prior_orders <> o.prior_orders
           OR n.avg_purchase_interval_days
              <> o.avg_days_between_prior_orders
    ) AS actual_value,
    0 AS expected_value,
    CASE
        WHEN COUNT(*) = 206209
         AND COUNT(*) FILTER (
             WHERE n.prior_orders <> o.prior_orders
                OR n.avg_purchase_interval_days
                   <> o.avg_days_between_prior_orders
         ) = 0
        THEN 'PASS' ELSE 'FAIL'
    END AS status
FROM warehouse.mv_customer_purchase_interval n
JOIN warehouse.mv_customer_behavior o
    ON n.user_key = o.user_key;

-- ============================================================
-- VALIDATION SUMMARY
-- ============================================================

SELECT
    'CUSTOMER PURCHASE INTERVAL VALIDATION COMPLETED'
        AS validation_summary,
    COUNT(*) AS total_customers,
    COUNT(DISTINCT user_key) AS unique_customers,
    COUNT(*) FILTER (
        WHERE purchase_cycle_segment IS NOT NULL
    ) AS classified_customers,
    COUNT(*) FILTER (
        WHERE interval_consistency_segment IS NOT NULL
    ) AS consistency_classified_customers
FROM warehouse.mv_customer_purchase_interval;
