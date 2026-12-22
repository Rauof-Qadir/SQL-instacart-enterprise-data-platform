
-- =====================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- STEP 20: RAW LAYER TABLE CREATION
-- =====================================================

-- 1. AISLES
CREATE TABLE IF NOT EXISTS raw.aisles (
    aisle_id INTEGER,
    aisle TEXT
);

-- 2. DEPARTMENTS
CREATE TABLE IF NOT EXISTS raw.departments (
    department_id INTEGER,
    department TEXT
);

-- 3. PRODUCTS
CREATE TABLE IF NOT EXISTS raw.products (
    product_id INTEGER,
    product_name TEXT,
    aisle_id INTEGER,
    department_id INTEGER
);

-- 4. ORDERS
CREATE TABLE IF NOT EXISTS raw.orders (
    order_id BIGINT,
    user_id BIGINT,
    eval_set TEXT,
    order_number INTEGER,
    order_dow SMALLINT,
    order_hour_of_day SMALLINT,
    days_since_prior_order NUMERIC(6,2)
);

-- 5. PRIOR ORDER PRODUCTS
CREATE TABLE IF NOT EXISTS raw.order_products_prior (
    order_id BIGINT,
    product_id INTEGER,
    add_to_cart_order INTEGER,
    reordered SMALLINT
);

-- 6. TRAIN ORDER PRODUCTS
CREATE TABLE IF NOT EXISTS raw.order_products_train (
    order_id BIGINT,
    product_id INTEGER,
    add_to_cart_order INTEGER,
    reordered SMALLINT
);
