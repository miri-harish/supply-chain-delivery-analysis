-- =====================================================================
-- 02_state_delivery_performance.sql
-- Business question: Which customer states get the slowest deliveries,
--                    and how far off the promised date are they?
-- Output: results/state_delivery_performance.csv (first 4 columns)
-- =====================================================================
USE supply_chain_db;

SELECT
    c.customer_state,
    COUNT(o.order_id) AS total_orders,

    -- Average days taken to deliver
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 2) AS avg_delivery_days,

    -- Average days over (+) or under (-) the estimated date
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date)), 2) AS avg_days_over_estimate
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_days_over_estimate DESC;
