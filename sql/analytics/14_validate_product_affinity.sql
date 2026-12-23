-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- PRODUCT AFFINITY VALIDATION
-- ============================================================

-- 1. Product affinity row count
SELECT
    'PRODUCT_PAIR_COUNT' AS validation,
    COUNT(*) AS actual_value,
    4945 AS expected_value,
    CASE WHEN COUNT(*) = 4945 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity;

-- 2. Duplicate product pairs
SELECT
    'DUPLICATE_PRODUCT_PAIRS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM (
    SELECT product_a_key, product_b_key
    FROM warehouse.mv_product_affinity
    GROUP BY product_a_key, product_b_key
    HAVING COUNT(*) > 1
) duplicates;

-- 3. Product key ordering
SELECT
    'INVALID_PAIR_KEY_ORDER' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity
WHERE product_a_key >= product_b_key;

-- 4. Pair order count validity
SELECT
    'INVALID_PAIR_ORDER_COUNTS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity
WHERE pair_orders < 1
   OR pair_orders > product_a_orders
   OR pair_orders > product_b_orders;

-- 5. Support calculation validation
SELECT
    'SUPPORT_CALCULATION' AS validation,
    COUNT(*) AS failed_rows,
    0 AS expected_failures,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity
WHERE support_pct IS DISTINCT FROM
    ROUND(
        100.0 * pair_orders / NULLIF(total_baskets, 0),
        4
    );

-- 6. Confidence A → B validation
SELECT
    'CONFIDENCE_A_TO_B' AS validation,
    COUNT(*) AS failed_rows,
    0 AS expected_failures,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity
WHERE confidence_a_to_b_pct IS DISTINCT FROM
    ROUND(
        100.0 * pair_orders / NULLIF(product_a_orders, 0),
        2
    );

-- 7. Confidence B → A validation
SELECT
    'CONFIDENCE_B_TO_A' AS validation,
    COUNT(*) AS failed_rows,
    0 AS expected_failures,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity
WHERE confidence_b_to_a_pct IS DISTINCT FROM
    ROUND(
        100.0 * pair_orders / NULLIF(product_b_orders, 0),
        2
    );

-- 8. Lift calculation validation
SELECT
    'LIFT_CALCULATION' AS validation,
    COUNT(*) AS failed_rows,
    0 AS expected_failures,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity
WHERE lift IS DISTINCT FROM
    ROUND(
        pair_orders::NUMERIC * total_baskets
        / NULLIF(product_a_orders::NUMERIC * product_b_orders, 0),
        4
    );

-- 9. Metric range validation
SELECT
    'INVALID_METRIC_RANGES' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_product_affinity
WHERE support_pct NOT BETWEEN 0 AND 100
   OR confidence_a_to_b_pct NOT BETWEEN 0 AND 100
   OR confidence_b_to_a_pct NOT BETWEEN 0 AND 100
   OR lift <= 0;