
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 38: LOAD WAREHOUSE DIMENSIONS
-- ============================================================

BEGIN;

-- 1. LOAD PRODUCT DIMENSION
INSERT INTO warehouse.dim_product (
    product_id,
    product_name,
    aisle_id,
    aisle_name,
    department_id,
    department_name
)
SELECT
    p.product_id,
    p.product_name,
    p.aisle_id,
    a.aisle,
    p.department_id,
    d.department
FROM staging.products p
JOIN staging.aisles a
    ON p.aisle_id = a.aisle_id
JOIN staging.departments d
    ON p.department_id = d.department_id;

-- 2. LOAD USER DIMENSION
INSERT INTO warehouse.dim_user (user_id)
SELECT DISTINCT user_id
FROM staging.orders;

-- 3. LOAD TIME DIMENSION
INSERT INTO warehouse.dim_time (
    time_key,
    hour_24,
    hour_label,
    time_period
)
SELECT
    hour_value,
    hour_value,
    LPAD(hour_value::TEXT, 2, '0') || ':00',
    CASE
        WHEN hour_value BETWEEN 5 AND 11 THEN 'Morning'
        WHEN hour_value BETWEEN 12 AND 16 THEN 'Afternoon'
        WHEN hour_value BETWEEN 17 AND 20 THEN 'Evening'
        ELSE 'Night'
    END
FROM generate_series(0, 23) AS hour_value;

COMMIT;
