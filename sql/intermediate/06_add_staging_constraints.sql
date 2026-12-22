-- ============================================================
-- INSTACART DATA PLATFORM
-- STEP 34: ADD STAGING CONSTRAINTS
-- ============================================================

BEGIN;

-- ------------------------------------------------------------
-- 1. PRIMARY KEY CONSTRAINTS
-- ------------------------------------------------------------

ALTER TABLE staging.aisles
ADD CONSTRAINT pk_staging_aisles
PRIMARY KEY (aisle_id);

ALTER TABLE staging.departments
ADD CONSTRAINT pk_staging_departments
PRIMARY KEY (department_id);

ALTER TABLE staging.products
ADD CONSTRAINT pk_staging_products
PRIMARY KEY (product_id);

ALTER TABLE staging.orders
ADD CONSTRAINT pk_staging_orders
PRIMARY KEY (order_id);

ALTER TABLE staging.order_products_prior
ADD CONSTRAINT pk_staging_prior
PRIMARY KEY (order_id, product_id);

ALTER TABLE staging.order_products_train
ADD CONSTRAINT pk_staging_train
PRIMARY KEY (order_id, product_id);


-- ------------------------------------------------------------
-- 2. FOREIGN KEY CONSTRAINTS
-- ------------------------------------------------------------

ALTER TABLE staging.products
ADD CONSTRAINT fk_staging_products_aisles
FOREIGN KEY (aisle_id)
REFERENCES staging.aisles (aisle_id);

ALTER TABLE staging.products
ADD CONSTRAINT fk_staging_products_departments
FOREIGN KEY (department_id)
REFERENCES staging.departments (department_id);

ALTER TABLE staging.order_products_prior
ADD CONSTRAINT fk_staging_prior_orders
FOREIGN KEY (order_id)
REFERENCES staging.orders (order_id);

ALTER TABLE staging.order_products_prior
ADD CONSTRAINT fk_staging_prior_products
FOREIGN KEY (product_id)
REFERENCES staging.products (product_id);

ALTER TABLE staging.order_products_train
ADD CONSTRAINT fk_staging_train_orders
FOREIGN KEY (order_id)
REFERENCES staging.orders (order_id);

ALTER TABLE staging.order_products_train
ADD CONSTRAINT fk_staging_train_products
FOREIGN KEY (product_id)
REFERENCES staging.products (product_id);

COMMIT;