-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 37: CREATE WAREHOUSE DIMENSIONS
-- ============================================================

BEGIN;

-- ------------------------------------------------------------
-- 1. PRODUCT DIMENSION
-- One row per product
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS warehouse.dim_product (
    product_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INTEGER NOT NULL UNIQUE,
    product_name TEXT NOT NULL,
    aisle_id INTEGER NOT NULL,
    aisle_name TEXT NOT NULL,
    department_id INTEGER NOT NULL,
    department_name TEXT NOT NULL
);


-- ------------------------------------------------------------
-- 2. USER DIMENSION
-- One row per user
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS warehouse.dim_user (
    user_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE
);


-- ------------------------------------------------------------
-- 3. TIME DIMENSION
-- One row per hour of day
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS warehouse.dim_time (
    time_key SMALLINT PRIMARY KEY,
    hour_24 SMALLINT NOT NULL UNIQUE,
    hour_label VARCHAR(20) NOT NULL,
    time_period VARCHAR(20) NOT NULL,

    CONSTRAINT chk_dim_time_hour
        CHECK (hour_24 BETWEEN 0 AND 23)
);

COMMIT;