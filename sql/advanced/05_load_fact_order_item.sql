
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 43: LOAD ORDER ITEM FACT
-- Grain: One row per product per order
-- ============================================================

BEGIN;

-- 1. LOAD PRIOR ORDER ITEMS
INSERT INTO warehouse.fact_order_item (
    order_id,
    product_key,
    add_to_cart_order,
    reordered,
    source_partition
)
SELECT
    p.order_id,
    dp.product_key,
    p.add_to_cart_order,
    p.reordered,
    'prior'
FROM staging.order_products_prior p
JOIN warehouse.dim_product dp
    ON p.product_id = dp.product_id;

-- 2. LOAD TRAIN ORDER ITEMS
INSERT INTO warehouse.fact_order_item (
    order_id,
    product_key,
    add_to_cart_order,
    reordered,
    source_partition
)
SELECT
    t.order_id,
    dp.product_key,
    t.add_to_cart_order,
    t.reordered,
    'train'
FROM staging.order_products_train t
JOIN warehouse.dim_product dp
    ON t.product_id = dp.product_id;

COMMIT;
