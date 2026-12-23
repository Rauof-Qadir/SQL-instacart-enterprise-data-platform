
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- MATERIALIZED REORDER BEHAVIOR INTELLIGENCE
-- ============================================================

CREATE MATERIALIZED VIEW warehouse.mv_reorder_behavior AS

SELECT *
FROM warehouse.v_reorder_behavior;

-- Unique index for order sequence and evaluation set
CREATE UNIQUE INDEX idx_mv_reorder_behavior_sequence
ON warehouse.mv_reorder_behavior (
    order_number,
    eval_set
);
