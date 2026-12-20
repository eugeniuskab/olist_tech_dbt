SELECT DISTINCT
    TRIM(o.order_id) AS order_id,
    TRIM(o.customer_id) AS customer_id,
    LOWER(TRIM(o.order_status)) AS order_status,
    o.order_purchase_timestamp::TIMESTAMP AS order_purchase_timestamp,
    o.order_approved_at::TIMESTAMP AS order_approved_at,
    o.order_delivered_carrier_date::TIMESTAMP AS order_delivered_carrier_date,
    o.order_delivered_customer_date::TIMESTAMP AS order_delivered_customer_date,
    o.order_estimated_delivery_date::TIMESTAMP AS order_estimated_delivery_date
FROM {{ source('bronze', 'orders') }} o
INNER JOIN {{ ref('stg_order_items') }} oi
    ON TRIM(o.order_id) = oi.order_id
WHERE LOWER(TRIM(o.order_status)) NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp IS NOT NULL
