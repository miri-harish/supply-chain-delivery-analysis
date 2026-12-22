-- =====================================================================
-- 04_kpi_summary.sql
-- Headline KPIs used in the README: overall late rate and late rate by state.
-- =====================================================================
USE supply_chain_db;

-- 4a. Overall delivery KPIs
SELECT
    COUNT(*)                                                                  AS delivered_orders,
    SUM(order_delivered_customer_date > order_estimated_delivery_date)       AS late_orders,
    ROUND(100 * AVG(order_delivered_customer_date > order_estimated_delivery_date), 2) AS late_rate_pct,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 2)  AS avg_delivery_days,
    ROUND(AVG(DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp)), 2)  AS avg_promised_days
FROM olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- 4b. Late-delivery rate by customer state
SELECT
    c.customer_state,
    COUNT(*)                                                                      AS total_orders,
    SUM(o.order_delivered_customer_date > o.order_estimated_delivery_date)       AS late_orders,
    ROUND(100 * AVG(o.order_delivered_customer_date > o.order_estimated_delivery_date), 2) AS late_rate_pct
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_rate_pct DESC;
