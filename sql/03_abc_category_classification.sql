-- =====================================================================
-- 03_abc_category_classification.sql
-- Business question: Which product categories drive most of the revenue?
-- Method: ABC (Pareto) classification on item revenue (price, excl. freight)
--         A = top 80% of cumulative revenue, B = next 15%, C = last 5%.
-- Output: results/abc_category_classification.csv
-- =====================================================================
USE supply_chain_db;

WITH ProductRevenue AS (
    -- Step 1: Total revenue and units per product category
    SELECT
        p.product_category_name,
        SUM(i.price)      AS total_revenue,
        COUNT(i.order_id) AS units_sold
    FROM olist_order_items_dataset i
    JOIN olist_products_dataset p ON i.product_id = p.product_id
    GROUP BY p.product_category_name
),
CumulativeRevenue AS (
    -- Step 2: Running total and overall total (window functions)
    SELECT
        product_category_name,
        total_revenue,
        units_sold,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total,
        SUM(total_revenue) OVER ()                            AS global_total
    FROM ProductRevenue
)
-- Step 3: Classify into A, B and C
SELECT
    product_category_name,
    total_revenue,
    units_sold,
    ROUND((running_total / global_total) * 100, 2) AS cumulative_percentage,
    CASE
        WHEN (running_total / global_total) <= 0.80 THEN 'A (High Value / High Priority)'
        WHEN (running_total / global_total) <= 0.95 THEN 'B (Moderate Value)'
        ELSE 'C (Low Value / Bulk Stock)'
    END AS abc_class
FROM CumulativeRevenue
ORDER BY total_revenue DESC;
