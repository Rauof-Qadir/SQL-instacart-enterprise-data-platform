-- ============================================================
-- Module 8: Customer Department Affinity
-- Validation Framework
-- ============================================================

-- 1. Materialized view row and entity counts
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT user_key) AS unique_customers,
    COUNT(DISTINCT department_id) AS departments
FROM warehouse.mv_customer_department_affinity;

-- 2. Item classification integrity
SELECT
    COUNT(*) FILTER (
        WHERE reordered_items + first_time_items <> total_items_purchased
    ) AS mismatched_rows,
    COUNT(*) FILTER (
        WHERE reordered_items < 0
           OR first_time_items < 0
           OR distinct_products_purchased > total_items_purchased
           OR department_orders > total_items_purchased
    ) AS invalid_rows
FROM warehouse.mv_customer_department_affinity;

-- 3. Percentage and ranking integrity
SELECT
    COUNT(*) FILTER (
        WHERE department_purchase_share_pct < 0
           OR department_purchase_share_pct > 100
    ) AS invalid_share_rows,
    COUNT(*) FILTER (
        WHERE reorder_rate_pct < 0 OR reorder_rate_pct > 100
    ) AS invalid_reorder_rows,
    COUNT(*) FILTER (
        WHERE department_preference_rank < 1
           OR department_preference_rank > customer_department_count
    ) AS invalid_rank_rows,
    COUNT(*) FILTER (
        WHERE department_name IS NULL
    ) AS missing_department_names
FROM warehouse.mv_customer_department_affinity;

-- 4. Customer purchase-share reconciliation
SELECT
    COUNT(*) AS customers_checked,
    COUNT(*) FILTER (
        WHERE ABS(customer_share - 100.0) > 0.1
    ) AS customers_with_share_mismatch
FROM (
    SELECT
        user_key,
        SUM(department_purchase_share_pct) AS customer_share
    FROM warehouse.mv_customer_department_affinity
    GROUP BY user_key
) customer_shares;

-- 5. Exactly one first preference per customer
SELECT
    COUNT(*) AS customers_checked,
    COUNT(*) FILTER (WHERE first_rank_count <> 1)
        AS customers_without_exactly_one_top_department
FROM (
    SELECT
        user_key,
        COUNT(*) FILTER (
            WHERE department_preference_rank = 1
        ) AS first_rank_count
    FROM warehouse.mv_customer_department_affinity
    GROUP BY user_key
) customer_ranks;

-- 6. Duplicate ranking positions
SELECT COUNT(*) AS duplicate_rank_positions
FROM (
    SELECT user_key, department_preference_rank
    FROM warehouse.mv_customer_department_affinity
    GROUP BY user_key, department_preference_rank
    HAVING COUNT(*) > 1
) duplicates;
