-- ============================================================
-- INSTACART DATA PLATFORM
-- STEP 32: VERIFY STAGING CONSTRAINTS
-- ============================================================

SELECT
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type
FROM information_schema.table_constraints tc
WHERE tc.constraint_schema = 'staging'
  AND tc.constraint_type IN ('PRIMARY KEY', 'FOREIGN KEY')
ORDER BY
    tc.constraint_type,
    tc.table_name,
    tc.constraint_name;