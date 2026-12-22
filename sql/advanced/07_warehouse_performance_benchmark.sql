
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 48: WAREHOUSE QUERY PERFORMANCE BENCHMARK
-- ============================================================

-- BENCHMARK 1: USER-LEVEL ORDER ANALYSIS
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    user_key,
    COUNT(*) AS total_orders
FROM warehouse.fact_order
WHERE user_key = 12345
GROUP BY user_key;

-- BENCHMARK 2: HOURLY ORDER ANALYSIS
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    time_key,
    COUNT(*) AS total_orders
FROM warehouse.fact_order
WHERE time_key = 10
GROUP BY time_key;

-- BENCHMARK 3: PRODUCT-LEVEL ANALYSIS
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    product_key,
    COUNT(*) AS total_order_lines,
    SUM(reordered) AS reordered_lines
FROM warehouse.fact_order_item
WHERE product_key = 12345
GROUP BY product_key;

-- BENCHMARK 4: MULTI-DIMENSIONAL JOIN
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    p.department_name,
    t.time_period,
    COUNT(*) AS total_order_lines,
    SUM(fi.reordered) AS reordered_lines
FROM warehouse.fact_order_item fi
JOIN warehouse.fact_order fo
    ON fi.order_id = fo.order_id
JOIN warehouse.dim_product p
    ON fi.product_key = p.product_key
JOIN warehouse.dim_time t
    ON fo.time_key = t.time_key
WHERE p.department_id = 1
GROUP BY
    p.department_name,
    t.time_period;
