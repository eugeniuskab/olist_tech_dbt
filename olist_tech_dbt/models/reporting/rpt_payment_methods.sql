SELECT
    pay.primary_payment_type,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.total_item_value)::NUMERIC(12, 2) AS total_value,
    ROUND(AVG(f.total_item_value), 2) AS avg_item_value,
    ROUND(AVG(pay.max_installments), 2) AS avg_installments
FROM {{ ref('fact_sales') }} f
INNER JOIN {{ ref('dim_payment') }} pay
    ON f.payment_order_id = pay.order_id
GROUP BY pay.primary_payment_type
ORDER BY total_orders DESC
