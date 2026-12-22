
-- =====================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 23: RAW DATA VERIFICATION
-- =====================================================

SELECT
    'aisles' AS table_name,
    COUNT(*) AS total_records
FROM raw.aisles

UNION ALL

SELECT
    'departments',
    COUNT(*)
FROM raw.departments

UNION ALL

SELECT
    'products',
    COUNT(*)
FROM raw.products

UNION ALL

SELECT
    'orders',
    COUNT(*)
FROM raw.orders

UNION ALL

SELECT
    'order_products_prior',
    COUNT(*)
FROM raw.order_products_prior

UNION ALL

SELECT
    'order_products_train',
    COUNT(*)
FROM raw.order_products_train

ORDER BY table_name;
