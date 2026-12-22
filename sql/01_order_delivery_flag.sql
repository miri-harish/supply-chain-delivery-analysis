-- =====================================================================
-- 01_order_delivery_flag.sql
-- Business question: Was each delivered order on time or late?
-- Output: one row per delivered order with actual vs promised delivery
--         days and a Delayed / On-Time flag.
-- =====================================================================
USE supply_chain_db;

SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    -- Actual delivery time (difference in days)
    DATEDIFF(order_delivered_customer_date, order_purchase_timestamp) AS actual_delivery_days,

    -- Promised delivery time
    DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp) AS estimated_delivery_days,

    -- Flag delayed orders
    CASE
        WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'Delayed'
        ELSE 'On-Time/Early'
    END AS delivery_status
FROM olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
LIMIT 100;  -- preview only; remove LIMIT to flag all 96,470 delivered orders
