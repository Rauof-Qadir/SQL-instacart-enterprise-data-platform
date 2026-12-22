
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 39: CREATE WAREHOUSE FACT TABLES
-- ============================================================

BEGIN;

-- 1. ORDER FACT
-- Grain: One row per order

CREATE TABLE IF NOT EXISTS warehouse.fact_order (
    order_id BIGINT PRIMARY KEY,

    user_key BIGINT NOT NULL,
    time_key SMALLINT NOT NULL,

    order_number INTEGER NOT NULL,
    order_dow SMALLINT NOT NULL,

    days_since_prior_order NUMERIC(6,2),

    eval_set VARCHAR(10) NOT NULL,

    CONSTRAINT fk_fact_order_user
        FOREIGN KEY (user_key)
        REFERENCES warehouse.dim_user(user_key),

    CONSTRAINT fk_fact_order_time
        FOREIGN KEY (time_key)
        REFERENCES warehouse.dim_time(time_key),

    CONSTRAINT chk_fact_order_dow
        CHECK (order_dow BETWEEN 0 AND 6),

    CONSTRAINT chk_fact_order_eval_set
        CHECK (eval_set IN ('prior', 'train', 'test'))
);

-- 2. ORDER ITEM FACT
-- Grain: One row per product per order

CREATE TABLE IF NOT EXISTS warehouse.fact_order_item (
    order_id BIGINT NOT NULL,
    product_key BIGINT NOT NULL,

    add_to_cart_order INTEGER NOT NULL,
    reordered SMALLINT NOT NULL,

    source_partition VARCHAR(10) NOT NULL,

    CONSTRAINT pk_fact_order_item
        PRIMARY KEY (order_id, product_key),

    CONSTRAINT fk_fact_item_order
        FOREIGN KEY (order_id)
        REFERENCES warehouse.fact_order(order_id),

    CONSTRAINT fk_fact_item_product
        FOREIGN KEY (product_key)
        REFERENCES warehouse.dim_product(product_key),

    CONSTRAINT chk_fact_item_reordered
        CHECK (reordered IN (0, 1)),

    CONSTRAINT chk_fact_item_partition
        CHECK (source_partition IN ('prior', 'train'))
);

COMMIT;
