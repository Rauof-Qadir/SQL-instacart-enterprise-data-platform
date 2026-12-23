
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- CUSTOMER BEHAVIOR INTELLIGENCE
-- MATERIALIZED VIEW
-- ============================================================

CREATE MATERIALIZED VIEW warehouse.mv_customer_behavior AS

SELECT *
FROM warehouse.v_customer_behavior;


-- Unique index for customer-level lookup
CREATE UNIQUE INDEX idx_mv_customer_behavior_user_key
ON warehouse.mv_customer_behavior (user_key);


-- Segment lookup index
CREATE INDEX idx_mv_customer_behavior_segment
ON warehouse.mv_customer_behavior (customer_segment);
