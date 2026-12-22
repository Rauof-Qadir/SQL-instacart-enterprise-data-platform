
CREATE OR REPLACE VIEW raw.v_raw_data_quality_summary AS

SELECT
    'aisles' AS table_name,
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(DISTINCT aisle_id) AS duplicate_keys
FROM raw.aisles

UNION ALL

SELECT
    'departments',
    COUNT(*),
    COUNT(*) - COUNT(DISTINCT department_id)
FROM raw.departments

UNION ALL

SELECT
    'products',
    COUNT(*),
    COUNT(*) - COUNT(DISTINCT product_id)
FROM raw.products

UNION ALL

SELECT
    'orders',
    COUNT(*),
    COUNT(*) - COUNT(DISTINCT order_id)
FROM raw.orders

UNION ALL

SELECT
    'order_products_prior',
    COUNT(*),
    COUNT(*) - COUNT(DISTINCT (order_id, product_id))
FROM raw.order_products_prior

UNION ALL

SELECT
    'order_products_train',
    COUNT(*),
    COUNT(*) - COUNT(DISTINCT (order_id, product_id))
FROM raw.order_products_train;
