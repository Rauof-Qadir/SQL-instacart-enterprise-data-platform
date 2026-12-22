-- ============================================================
-- INSTACART DATA PLATFORM
-- STEP 28: STAGING INTEGRITY AUDIT
-- ============================================================

-- 1. PRIMARY KEY DUPLICATES

SELECT 'aisles' AS table_name,
       COUNT(*) - COUNT(DISTINCT aisle_id) AS duplicate_keys
FROM staging.aisles

UNION ALL

SELECT 'departments',
       COUNT(*) - COUNT(DISTINCT department_id)
FROM staging.departments

UNION ALL

SELECT 'products',
       COUNT(*) - COUNT(DISTINCT product_id)
FROM staging.products

UNION ALL

SELECT 'orders',
       COUNT(*) - COUNT(DISTINCT order_id)
FROM staging.orders;


-- 2. COMPOSITE KEY DUPLICATES

SELECT 'order_products_prior' AS table_name,
       COUNT(*) - COUNT(DISTINCT (order_id, product_id))
           AS duplicate_keys
FROM staging.order_products_prior

UNION ALL

SELECT 'order_products_train',
       COUNT(*) - COUNT(DISTINCT (order_id, product_id))
FROM staging.order_products_train;


-- 3. FOREIGN KEY ORPHAN CHECKS

SELECT
    'products_to_aisles' AS check_name,
    COUNT(*) AS orphan_records
FROM staging.products p
LEFT JOIN staging.aisles a
    ON p.aisle_id = a.aisle_id
WHERE a.aisle_id IS NULL

UNION ALL

SELECT
    'products_to_departments',
    COUNT(*)
FROM staging.products p
LEFT JOIN staging.departments d
    ON p.department_id = d.department_id
WHERE d.department_id IS NULL

UNION ALL

SELECT
    'prior_to_orders',
    COUNT(*)
FROM staging.order_products_prior op
LEFT JOIN staging.orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'prior_to_products',
    COUNT(*)
FROM staging.order_products_prior op
LEFT JOIN staging.products p
    ON op.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'train_to_orders',
    COUNT(*)
FROM staging.order_products_train op
LEFT JOIN staging.orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'train_to_products',
    COUNT(*)
FROM staging.order_products_train op
LEFT JOIN staging.products p
    ON op.product_id = p.product_id
WHERE p.product_id IS NULL;