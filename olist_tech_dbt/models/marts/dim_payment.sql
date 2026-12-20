SELECT
    order_id,
    primary_payment_type,
    max_installments,
    total_payment_value
FROM {{ ref('stg_order_payments') }}