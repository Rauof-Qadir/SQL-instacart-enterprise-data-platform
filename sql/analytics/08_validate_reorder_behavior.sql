
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- REORDER BEHAVIOR VALIDATION
-- ============================================================

-- 1. Materialized view row count
SELECT
    'MATERIALIZED_VIEW_ROW_COUNT' AS validation,
    COUNT(*) AS actual_value,
    196 AS expected_value,
    CASE
        WHEN COUNT(*) = 196 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_reorder_behavior;


-- 2. Duplicate sequence keys
SELECT
    'DUPLICATE_SEQUENCE_KEYS' AS validation,
    COUNT(*) AS actual_value,
    0 AS expected_value,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM (
    SELECT order_number, eval_set
    FROM warehouse.mv_reorder_behavior
    GROUP BY order_number, eval_set
    HAVING COUNT(*) > 1
) duplicates;


-- 3. Total purchased items reconciliation
SELECT
    'TOTAL_ITEMS_RECONCILIATION' AS validation,
    SUM(total_items_purchased) AS actual_value,
    (
        SELECT COUNT(*)
        FROM warehouse.fact_order_item
    ) AS expected_value,
    CASE
        WHEN SUM(total_items_purchased) = (
            SELECT COUNT(*)
            FROM warehouse.fact_order_item
        ) THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_reorder_behavior;


-- 4. Reordered items reconciliation
SELECT
    'REORDERED_ITEMS_RECONCILIATION' AS validation,
    SUM(reordered_items) AS actual_value,
    (
        SELECT SUM(reordered)
        FROM warehouse.fact_order_item
    ) AS expected_value,
    CASE
        WHEN SUM(reordered_items) = (
            SELECT SUM(reordered)
            FROM warehouse.fact_order_item
        ) THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_reorder_behavior;


-- 5. First-time items reconciliation
SELECT
    'FIRST_TIME_ITEMS_RECONCILIATION' AS validation,
    SUM(first_time_items) AS actual_value,
    (
        SELECT COUNT(*) - SUM(reordered)
        FROM warehouse.fact_order_item
    ) AS expected_value,
    CASE
        WHEN SUM(first_time_items) = (
            SELECT COUNT(*) - SUM(reordered)
            FROM warehouse.fact_order_item
        ) THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_reorder_behavior;


-- 6. Reorder rate validity
SELECT
    'REORDER_RATE_RANGE' AS validation,
    COUNT(*) FILTER (
        WHERE reorder_rate_pct < 0
           OR reorder_rate_pct > 100
           OR reorder_rate_pct IS NULL
    ) AS actual_value,
    0 AS expected_value,
    CASE
        WHEN COUNT(*) FILTER (
            WHERE reorder_rate_pct < 0
               OR reorder_rate_pct > 100
               OR reorder_rate_pct IS NULL
        ) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_reorder_behavior;


-- 7. Item count reconciliation
SELECT
    'ITEM_CLASSIFICATION_RECONCILIATION' AS validation,
    SUM(total_items_purchased) AS actual_value,
    SUM(reordered_items + first_time_items) AS expected_value,
    CASE
        WHEN SUM(total_items_purchased) =
             SUM(reordered_items + first_time_items)
        THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM warehouse.mv_reorder_behavior;
