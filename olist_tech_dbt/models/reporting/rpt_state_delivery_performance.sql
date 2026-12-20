SELECT
    c.customer_state,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.price)::NUMERIC(12, 2) AS total_revenue,
    ROUND(AVG(f.freight_value), 2) AS avg_freight_value,
    ROUND(AVG(f.delivery_days), 1) AS avg_delivery_days
FROM {{ ref('fact_sales') }} f
INNER JOIN {{ ref('dim_customer') }} c
    ON f.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC
