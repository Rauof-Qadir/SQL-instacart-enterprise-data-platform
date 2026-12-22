
-- ============================================================
-- INSTACART ENTERPRISE GROCERY INTELLIGENCE PLATFORM
-- STEP 24: CONSOLIDATED RAW DATA QUALITY AUDIT
-- PostgreSQL 18
-- ============================================================

-- 1. TABLE ROW COUNT AUDIT

SELECT
    'ROW_COUNT' AS audit_category,
    table_name,
    total_records::BIGINT AS actual_value,
    expected_records::BIGINT AS expected_value,
    CASE
        WHEN total_records = expected_records THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM (
    SELECT 'aisles' AS table_name,
           COUNT(*) AS total_records, 134 AS expected_records
    FROM raw.aisles

    UNION ALL

    SELECT 'departments', COUNT(*), 21
    FROM raw.departments

    UNION ALL

    SELECT 'products', COUNT(*), 49688
    FROM raw.products

    UNION ALL

    SELECT 'orders', COUNT(*), 3421083
    FROM raw.orders

    UNION ALL

    SELECT 'order_products_prior', COUNT(*), 32434489
    FROM raw.order_products_prior

    UNION ALL

    SELECT 'order_products_train', COUNT(*), 1384617
    FROM raw.order_products_train
) counts

UNION ALL

-- 2. PRIMARY KEY DUPLICATE AUDIT

SELECT
    'PRIMARY_KEY_DUPLICATES',
    'aisles',
    COUNT(*) - COUNT(DISTINCT aisle_id),
    0,
    CASE WHEN COUNT(*) = COUNT(DISTINCT aisle_id)
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.aisles

UNION ALL

SELECT
    'PRIMARY_KEY_DUPLICATES',
    'departments',
    COUNT(*) - COUNT(DISTINCT department_id),
    0,
    CASE WHEN COUNT(*) = COUNT(DISTINCT department_id)
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.departments

UNION ALL

SELECT
    'PRIMARY_KEY_DUPLICATES',
    'products',
    COUNT(*) - COUNT(DISTINCT product_id),
    0,
    CASE WHEN COUNT(*) = COUNT(DISTINCT product_id)
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.products

UNION ALL

SELECT
    'PRIMARY_KEY_DUPLICATES',
    'orders',
    COUNT(*) - COUNT(DISTINCT order_id),
    0,
    CASE WHEN COUNT(*) = COUNT(DISTINCT order_id)
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.orders

UNION ALL

-- 3. COMPOSITE KEY DUPLICATE AUDIT

SELECT
    'COMPOSITE_KEY_DUPLICATES',
    'order_products_prior',
    COUNT(*) - COUNT(DISTINCT (order_id, product_id)),
    0,
    CASE WHEN COUNT(*) = COUNT(DISTINCT (order_id, product_id))
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.order_products_prior

UNION ALL

SELECT
    'COMPOSITE_KEY_DUPLICATES',
    'order_products_train',
    COUNT(*) - COUNT(DISTINCT (order_id, product_id)),
    0,
    CASE WHEN COUNT(*) = COUNT(DISTINCT (order_id, product_id))
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.order_products_train

UNION ALL

-- 4. FOREIGN KEY INTEGRITY AUDIT

SELECT
    'FOREIGN_KEY_ORPHANS',
    'products → aisles',
    COUNT(*) FILTER (WHERE a.aisle_id IS NULL),
    0,
    CASE WHEN COUNT(*) FILTER (WHERE a.aisle_id IS NULL) = 0
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.products p
LEFT JOIN raw.aisles a ON p.aisle_id = a.aisle_id

UNION ALL

SELECT
    'FOREIGN_KEY_ORPHANS',
    'products → departments',
    COUNT(*) FILTER (WHERE d.department_id IS NULL),
    0,
    CASE WHEN COUNT(*) FILTER (WHERE d.department_id IS NULL) = 0
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.products p
LEFT JOIN raw.departments d ON p.department_id = d.department_id

UNION ALL

SELECT
    'FOREIGN_KEY_ORPHANS',
    'prior → orders',
    COUNT(*) FILTER (WHERE o.order_id IS NULL),
    0,
    CASE WHEN COUNT(*) FILTER (WHERE o.order_id IS NULL) = 0
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.order_products_prior op
LEFT JOIN raw.orders o ON op.order_id = o.order_id

UNION ALL

SELECT
    'FOREIGN_KEY_ORPHANS',
    'prior → products',
    COUNT(*) FILTER (WHERE p.product_id IS NULL),
    0,
    CASE WHEN COUNT(*) FILTER (WHERE p.product_id IS NULL) = 0
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.order_products_prior op
LEFT JOIN raw.products p ON op.product_id = p.product_id

UNION ALL

SELECT
    'FOREIGN_KEY_ORPHANS',
    'train → orders',
    COUNT(*) FILTER (WHERE o.order_id IS NULL),
    0,
    CASE WHEN COUNT(*) FILTER (WHERE o.order_id IS NULL) = 0
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.order_products_train op
LEFT JOIN raw.orders o ON op.order_id = o.order_id

UNION ALL

SELECT
    'FOREIGN_KEY_ORPHANS',
    'train → products',
    COUNT(*) FILTER (WHERE p.product_id IS NULL),
    0,
    CASE WHEN COUNT(*) FILTER (WHERE p.product_id IS NULL) = 0
         THEN 'PASS' ELSE 'FAIL' END
FROM raw.order_products_train op
LEFT JOIN raw.products p ON op.product_id = p.product_id

UNION ALL

-- 5. NULL VALUE AUDIT

SELECT
    'NULL_VALUES',
    'orders.days_since_prior_order',
    COUNT(*) FILTER (
        WHERE days_since_prior_order IS NULL
    ),
    206209,
    CASE
        WHEN COUNT(*) FILTER (
            WHERE days_since_prior_order IS NULL
        ) = 206209 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM raw.orders

ORDER BY audit_category, table_name;
