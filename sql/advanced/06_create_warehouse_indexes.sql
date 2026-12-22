
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 46: CREATE WAREHOUSE PERFORMANCE INDEXES
-- ============================================================

-- USER-LEVEL ANALYTICS
CREATE INDEX IF NOT EXISTS idx_fact_order_user_key
ON warehouse.fact_order (user_key);

-- TIME-BASED ANALYTICS
CREATE INDEX IF NOT EXISTS idx_fact_order_time_key
ON warehouse.fact_order (time_key);

-- PRODUCT-LEVEL ANALYTICS
CREATE INDEX IF NOT EXISTS idx_fact_order_item_product_key
ON warehouse.fact_order_item (product_key);

-- INDEX SUMMARY
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'warehouse'
ORDER BY tablename, indexname;
