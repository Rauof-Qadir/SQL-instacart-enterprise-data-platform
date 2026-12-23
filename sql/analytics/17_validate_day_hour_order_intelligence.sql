-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- DAY × HOUR ORDER INTELLIGENCE VALIDATION
-- ============================================================

WITH validation_results AS (

    -- 1. Expected 168 day-hour combinations
    SELECT
        1 AS test_id,
        'DAY_HOUR_ROW_COUNT' AS test_name,
        CASE
            WHEN COUNT(*) = 168 THEN 'PASS'
            ELSE 'FAIL'
        END AS status,
        COUNT(*)::text AS actual_value,
        '168' AS expected_value
    FROM warehouse.mv_day_hour_order_intelligence

    UNION ALL

    -- 2. Seven distinct days
    SELECT
        2,
        'DISTINCT_DAYS',
        CASE
            WHEN COUNT(DISTINCT order_dow) = 7 THEN 'PASS'
            ELSE 'FAIL'
        END,
        COUNT(DISTINCT order_dow)::text,
        '7'
    FROM warehouse.mv_day_hour_order_intelligence

    UNION ALL

    -- 3. Twenty-four distinct hours
    SELECT
        3,
        'DISTINCT_HOURS',
        CASE
            WHEN COUNT(DISTINCT time_key) = 24 THEN 'PASS'
            ELSE 'FAIL'
        END,
        COUNT(DISTINCT time_key)::text,
        '24'
    FROM warehouse.mv_day_hour_order_intelligence

    UNION ALL

    -- 4. No duplicate day-hour combinations
    SELECT
        4,
        'DUPLICATE_DAY_HOUR_KEYS',
        CASE
            WHEN COUNT(*) = 0 THEN 'PASS'
            ELSE 'FAIL'
        END,
        COUNT(*)::text,
        '0'
    FROM (
        SELECT order_dow, time_key
        FROM warehouse.mv_day_hour_order_intelligence
        GROUP BY order_dow, time_key
        HAVING COUNT(*) > 1
    ) duplicates

    UNION ALL

    -- 5. Reconcile materialized view orders with source fact
    SELECT
        5,
        'TOTAL_ORDER_RECONCILIATION',
        CASE
            WHEN mv.total_orders = source.total_orders THEN 'PASS'
            ELSE 'FAIL'
        END,
        mv.total_orders::text,
        source.total_orders::text
    FROM
        (SELECT SUM(total_orders) AS total_orders
         FROM warehouse.mv_day_hour_order_intelligence) mv
    CROSS JOIN
        (SELECT COUNT(*) AS total_orders
         FROM warehouse.fact_order) source

    UNION ALL

    -- 6. Daily order totals reconcile with source
    SELECT
        6,
        'DAILY_ORDER_RECONCILIATION',
        CASE
            WHEN COUNT(*) = 0 THEN 'PASS'
            ELSE 'FAIL'
        END,
        COUNT(*)::text,
        '0 mismatches'
    FROM (
        SELECT
            source.order_dow,
            source.source_orders,
            mv.mv_orders
        FROM (
            SELECT order_dow, COUNT(*) AS source_orders
            FROM warehouse.fact_order
            GROUP BY order_dow
        ) source
        FULL JOIN (
            SELECT order_dow, SUM(total_orders) AS mv_orders
            FROM warehouse.mv_day_hour_order_intelligence
            GROUP BY order_dow
        ) mv
            ON source.order_dow = mv.order_dow
        WHERE
            COALESCE(source.source_orders, 0)
            <> COALESCE(mv.mv_orders, 0)
    ) daily_mismatches

    UNION ALL

    -- 7. Global order percentages approximately equal 100%
    SELECT
        7,
        'GLOBAL_PERCENTAGE_TOTAL',
        CASE
            WHEN ABS(SUM(order_percentage) - 100.0) <= 0.05
                THEN 'PASS'
            ELSE 'FAIL'
        END,
        ROUND(SUM(order_percentage), 4)::text,
        'Approximately 100%'
    FROM warehouse.mv_day_hour_order_intelligence

    UNION ALL

    -- 8. Within-day percentages approximately equal 100%
    SELECT
        8,
        'WITHIN_DAY_PERCENTAGE_TOTAL',
        CASE
            WHEN COUNT(*) = 7 THEN 'PASS'
            ELSE 'FAIL'
        END,
        COUNT(*) FILTER (
            WHERE ABS(within_day_total - 100.0) > 0.05
        )::text,
        '0 days outside tolerance'
    FROM (
        SELECT
            order_dow,
            SUM(percentage_within_day) AS within_day_total
        FROM warehouse.mv_day_hour_order_intelligence
        GROUP BY order_dow
    ) daily_percentages

    UNION ALL

    -- 9. No negative order counts or invalid percentages
    SELECT
        9,
        'METRIC_RANGE_VALIDATION',
        CASE
            WHEN COUNT(*) = 0 THEN 'PASS'
            ELSE 'FAIL'
        END,
        COUNT(*)::text,
        '0 invalid rows'
    FROM warehouse.mv_day_hour_order_intelligence
    WHERE
        total_orders < 0
        OR order_percentage < 0
        OR percentage_within_day < 0
        OR percentage_within_day > 100
)

SELECT
    test_id,
    test_name,
    status,
    actual_value,
    expected_value
FROM validation_results
ORDER BY test_id;