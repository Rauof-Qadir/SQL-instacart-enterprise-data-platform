-- ============================================================
-- INSTACART DATA PLATFORM
-- STEP 27: LOAD RAW DATA INTO STAGING
-- Full Refresh Pipeline
-- ============================================================

BEGIN;

TRUNCATE TABLE
    staging.order_products_prior,
    staging.order_products_train,
    staging.orders,
    staging.products,
    staging.aisles,
    staging.departments;

INSERT INTO staging.aisles
SELECT aisle_id, aisle
FROM raw.aisles;

INSERT INTO staging.departments
SELECT department_id, department
FROM raw.departments;

INSERT INTO staging.products
SELECT product_id, product_name, aisle_id, department_id
FROM raw.products;

INSERT INTO staging.orders
SELECT
    order_id,
    user_id,
    eval_set,
    order_number,
    order_dow,
    order_hour_of_day,
    days_since_prior_order
FROM raw.orders;

INSERT INTO staging.order_products_prior
SELECT order_id, product_id, add_to_cart_order, reordered
FROM raw.order_products_prior;

INSERT INTO staging.order_products_train
SELECT order_id, product_id, add_to_cart_order, reordered
FROM raw.order_products_train;

COMMIT;