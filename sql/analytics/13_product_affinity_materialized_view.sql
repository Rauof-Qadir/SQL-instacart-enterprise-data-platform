
-- ============================================================
-- INSTACART ENTERPRISE DATA PLATFORM
-- PRODUCT AFFINITY INTELLIGENCE
-- TOP 100 PRODUCT ASSOCIATION ANALYSIS
-- ============================================================

CREATE MATERIALIZED VIEW warehouse.mv_product_affinity AS

WITH top_products AS (

    -- Select 100 most frequently purchased products
    SELECT
        product_key,
        product_name,
        department_name,
        total_units_purchased

    FROM warehouse.mv_product_performance

    ORDER BY total_units_purchased DESC

    LIMIT 100
),

basket_products AS (

    -- Keep only selected products in each basket
    SELECT
        foi.order_id,
        foi.product_key

    FROM warehouse.fact_order_item foi

    INNER JOIN top_products tp
        ON foi.product_key = tp.product_key
),

product_order_counts AS (

    -- Number of baskets containing each product
    SELECT
        product_key,
        COUNT(*) AS product_orders

    FROM basket_products

    GROUP BY product_key
),

product_pairs AS (

    -- Generate unique unordered product pairs
    SELECT
        a.product_key AS product_a_key,
        b.product_key AS product_b_key,

        COUNT(*) AS pair_orders

    FROM basket_products a

    INNER JOIN basket_products b
        ON a.order_id = b.order_id
       AND a.product_key < b.product_key

    GROUP BY
        a.product_key,
        b.product_key
),

basket_totals AS (

    SELECT COUNT(*) AS total_baskets
    FROM warehouse.mv_basket_size
)

SELECT
    pp.product_a_key,
    pa.product_name AS product_a,
    pa.department_name AS department_a,

    pp.product_b_key,
    pb.product_name AS product_b,
    pb.department_name AS department_b,

    pp.pair_orders,

    pca.product_orders AS product_a_orders,
    pcb.product_orders AS product_b_orders,

    bt.total_baskets,

    -- Support: percentage of all baskets containing both products
    ROUND(
        100.0 * pp.pair_orders
        / NULLIF(bt.total_baskets, 0),
        4
    ) AS support_pct,

    -- Confidence: probability of B given A
    ROUND(
        100.0 * pp.pair_orders
        / NULLIF(pca.product_orders, 0),
        2
    ) AS confidence_a_to_b_pct,

    -- Confidence: probability of A given B
    ROUND(
        100.0 * pp.pair_orders
        / NULLIF(pcb.product_orders, 0),
        2
    ) AS confidence_b_to_a_pct,

    -- Lift: observed pair frequency vs independent expectation
    ROUND(
        pp.pair_orders::NUMERIC * bt.total_baskets
        / NULLIF(
            pca.product_orders::NUMERIC
            * pcb.product_orders,
            0
        ),
        4
    ) AS lift

FROM product_pairs pp

INNER JOIN top_products pa
    ON pp.product_a_key = pa.product_key

INNER JOIN top_products pb
    ON pp.product_b_key = pb.product_key

INNER JOIN product_order_counts pca
    ON pp.product_a_key = pca.product_key

INNER JOIN product_order_counts pcb
    ON pp.product_b_key = pcb.product_key

CROSS JOIN basket_totals bt;


-- Unique product-pair lookup
CREATE UNIQUE INDEX idx_mv_product_affinity_pair
ON warehouse.mv_product_affinity (
    product_a_key,
    product_b_key
);


-- Frequently co-purchased product pairs
CREATE INDEX idx_mv_product_affinity_pair_orders
ON warehouse.mv_product_affinity (pair_orders DESC);


-- High-lift association lookup
CREATE INDEX idx_mv_product_affinity_lift
ON warehouse.mv_product_affinity (lift DESC);
