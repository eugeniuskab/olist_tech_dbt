SELECT
    TRIM(order_id) AS order_id,
    MIN(LOWER(TRIM(payment_type))) AS primary_payment_type,
    MAX(payment_installments)::INT AS max_installments,
    SUM(payment_value)::NUMERIC(10, 2) AS total_payment_value
FROM {{ source('bronze', 'order_payments') }}
WHERE payment_value > 0
GROUP BY TRIM(order_id)
