-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- BASKET SIZE VALIDATION
-- ============================================================

-- 1. Basket count reconciliation
SELECT
    'BASKET_COUNT' AS validation,
    COUNT(*) AS actual_value,
    (SELECT COUNT(DISTINCT order_id)
     FROM warehouse.fact_order_item) AS expected_value,
    CASE
        WHEN COUNT(*) = (
            SELECT COUNT(DISTINCT order_id)
            FROM warehouse.fact_order_item
        ) THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_basket_size;

-- 2. Duplicate basket keys
SELECT
    'DUPLICATE_BASKET_KEYS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM (
    SELECT order_id
    FROM warehouse.mv_basket_size
    GROUP BY order_id
    HAVING COUNT(*) > 1
) duplicates;

-- 3. Invalid basket sizes
SELECT
    'INVALID_BASKET_SIZES' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_basket_size
WHERE basket_size < 1;

-- 4. Total item reconciliation
SELECT
    'TOTAL_ITEM_RECONCILIATION' AS validation,
    SUM(basket_size) AS actual_value,
    (SELECT COUNT(*)
     FROM warehouse.fact_order_item) AS expected_value,
    CASE
        WHEN SUM(basket_size) = (
            SELECT COUNT(*)
            FROM warehouse.fact_order_item
        ) THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_basket_size;

-- 5. Reordered item reconciliation
SELECT
    'REORDERED_ITEM_RECONCILIATION' AS validation,
    SUM(reordered_items) AS actual_value,
    (SELECT SUM(reordered)
     FROM warehouse.fact_order_item) AS expected_value,
    CASE
        WHEN SUM(reordered_items) = (
            SELECT SUM(reordered)
            FROM warehouse.fact_order_item
        ) THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_basket_size;

-- 6. First-time item reconciliation
SELECT
    'FIRST_TIME_ITEM_RECONCILIATION' AS validation,
    SUM(first_time_items) AS actual_value,
    (SELECT COUNT(*) - SUM(reordered)
     FROM warehouse.fact_order_item) AS expected_value,
    CASE
        WHEN SUM(first_time_items) = (
            SELECT COUNT(*) - SUM(reordered)
            FROM warehouse.fact_order_item
        ) THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_basket_size;

-- 7. Basket item classification
SELECT
    'BASKET_ITEM_CLASSIFICATION' AS validation,
    COUNT(*) AS failed_baskets,
    0 AS expected_failures,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_basket_size
WHERE basket_size <> reordered_items + first_time_items;

-- 8. Basket reorder rate calculation
SELECT
    'BASKET_REORDER_RATE' AS validation,
    COUNT(*) AS failed_baskets,
    0 AS expected_failures,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_basket_size
WHERE basket_reorder_rate_pct IS DISTINCT FROM
    ROUND(
        100.0 * reordered_items / NULLIF(basket_size, 0),
        2
    );

-- 9. Invalid reorder rate range
SELECT
    'INVALID_REORDER_RATE_RANGE' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM warehouse.mv_basket_size
WHERE basket_reorder_rate_pct NOT BETWEEN 0 AND 100;